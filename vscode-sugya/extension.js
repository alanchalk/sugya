const vscode = require("vscode");
const path = require("path");
const fs = require("fs");
const { execFile } = require("child_process");

const DIAGNOSTIC_SOURCE = "Sugya";

const WINDOWS = process.platform === "win32";

function shellQuote(value) {
  if (WINDOWS) {
    return `"${value}"`;
  }
  return `'${String(value).replace(/'/g, `'\"'\"'`)}'`;
}

function workspaceRoot(document) {
  const folder = vscode.workspace.getWorkspaceFolder(document.uri);
  return folder ? folder.uri.fsPath : path.dirname(document.uri.fsPath);
}

async function resolveCompiler(document, extensionPath) {
  let configured = vscode.workspace
    .getConfiguration("sugya")
    .get("compilerPath", "./sugya");
  // The Windows launcher sits beside the shell launcher.
  if (WINDOWS && !path.extname(configured)) {
    configured += ".cmd";
  }

  const candidates = [];
  if (path.isAbsolute(configured)) {
    candidates.push(configured);
  } else {
    const folder = vscode.workspace.getWorkspaceFolder(document.uri);
    if (folder) {
      candidates.push(path.resolve(folder.uri.fsPath, configured));
    }
    candidates.push(path.resolve(path.dirname(document.uri.fsPath), configured));
    candidates.push(path.resolve(extensionPath, configured));
  }

  for (const candidate of candidates) {
    try {
      await fs.promises.access(candidate, fs.constants.F_OK);
      return candidate;
    } catch (_) {
      // Try the next candidate.
    }
  }

  throw new Error(
    `Cannot find the Sugya launcher "${configured}". ` +
      "Set sugya.compilerPath to its absolute path."
  );
}

function compilerArguments(mode, document, optimized) {
  const args = [mode, document.uri.fsPath];
  if (optimized) {
    args.push("-O");
  }
  return args;
}

function runCompiler(compilerPath, mode, document, optimized) {
  const cwd = workspaceRoot(document);
  const args = compilerArguments(mode, document, optimized);
  // cmd /s strips the outer quotes and keeps the ones around each argument.
  const [program, programArgs] = WINDOWS
    ? ["cmd.exe", ["/d", "/s", "/c", `"${[compilerPath, ...args].map(shellQuote).join(" ")}"`]]
    : ["bash", [compilerPath, ...args]];
  return new Promise((resolve) => {
    execFile(
      program,
      programArgs,
      {
        cwd,
        windowsVerbatimArguments: WINDOWS,
        maxBuffer: 5 * 1024 * 1024
      },
      (error, stdout, stderr) => {
        resolve({
          error,
          stdout: String(stdout || ""),
          stderr: String(stderr || "")
        });
      }
    );
  });
}

async function currentSugyaDocument() {
  const editor = vscode.window.activeTextEditor;
  if (!editor || editor.document.languageId !== "sugya") {
    throw new Error("Open a Sugya file first.");
  }
  await editor.document.save();
  return editor.document;
}

function compilerError(result) {
  const text = result.stderr.trim() || result.error?.message || "Compiler failed.";
  const match = text.match(/קשיא בשורה (\d+) — ([^\r\n]+)/);
  if (match) {
    return `Line ${match[1]}: ${match[2]}`;
  }
  return text;
}

function parseDiagnostic(document, stderr) {
  const match = stderr.match(/קשיא בשורה (\d+) — ([^\r\n]+)/);
  if (!match) {
    return null;
  }

  const line = Math.max(0, Number(match[1]) - 1);
  const lineLength = line < document.lineCount
    ? document.lineAt(line).text.length
    : 0;
  const range = new vscode.Range(line, 0, line, lineLength);
  return new vscode.Diagnostic(
    range,
    match[2],
    vscode.DiagnosticSeverity.Error
  );
}

async function checkDocument(document, compilerPath, diagnostics) {
  const config = vscode.workspace.getConfiguration("sugya");
  const optimized = config.get("optimized", false);
  const result = await runCompiler(
    compilerPath,
    "asm",
    document,
    optimized
  );

  diagnostics.delete(document.uri);
  if (result.error) {
    const diagnostic = parseDiagnostic(document, result.stderr);
    if (diagnostic) {
      diagnostic.source = DIAGNOSTIC_SOURCE;
      diagnostics.set(document.uri, [diagnostic]);
      return [diagnostic];
    }
    throw new Error(compilerError(result));
  }
  return [];
}

function terminalCommand(compilerPath, mode, document, optimized) {
  const args = compilerArguments(mode, document, optimized);
  const command = [compilerPath, ...args].map(shellQuote).join(" ");
  return WINDOWS ? command : `bash ${command}`;
}

async function getCompilerAndDocument(context) {
  const document = await currentSugyaDocument();
  const compilerPath = await resolveCompiler(document, context.extensionPath);
  return { document, compilerPath };
}

function activate(context) {
  const diagnostics =
    vscode.languages.createDiagnosticCollection(DIAGNOSTIC_SOURCE);
  context.subscriptions.push(diagnostics);

  async function runCommand(mode) {
    try {
      const { document, compilerPath } =
        await getCompilerAndDocument(context);
      const config = vscode.workspace.getConfiguration("sugya");
      const optimized = config.get("optimized", false);
      const terminal = vscode.window.createTerminal({
        name: "Sugya",
        cwd: workspaceRoot(document),
        shellPath: WINDOWS ? "cmd.exe" : undefined
      });
      terminal.sendText(
        terminalCommand(compilerPath, mode, document, optimized)
      );
      terminal.show();
    } catch (error) {
      vscode.window.showErrorMessage(error.message);
    }
  }

  context.subscriptions.push(
    vscode.commands.registerCommand("sugya.run", () => runCommand("run")),
    vscode.commands.registerCommand("sugya.build", () => runCommand("build")),
    vscode.commands.registerCommand("sugya.asm", async () => {
      try {
        const { document, compilerPath } =
          await getCompilerAndDocument(context);
        const config = vscode.workspace.getConfiguration("sugya");
        const optimized = config.get("optimized", false);
        const result = await runCompiler(
          compilerPath,
          "asm",
          document,
          optimized
        );
        if (result.error) {
          throw new Error(compilerError(result));
        }
        const assembly = await vscode.workspace.openTextDocument({
          language: "plaintext",
          content: result.stdout
        });
        await vscode.window.showTextDocument(assembly);
      } catch (error) {
        vscode.window.showErrorMessage(error.message);
      }
    }),
    vscode.commands.registerCommand("sugya.check", async () => {
      try {
        const { document, compilerPath } =
          await getCompilerAndDocument(context);
        const found = await checkDocument(
          document,
          compilerPath,
          diagnostics
        );
        if (found.length) {
          vscode.window.showErrorMessage(
            `Sugya check failed: ${found[0].message}`
          );
        } else {
          vscode.window.showInformationMessage("Sugya check passed.");
        }
      } catch (error) {
        vscode.window.showErrorMessage(error.message);
      }
    })
  );

  async function checkIfEnabled(document) {
    if (
      document.languageId !== "sugya" ||
      document.isUntitled ||
      !vscode.workspace.getConfiguration("sugya").get("checkOnSave", true)
    ) {
      return;
    }
    try {
      const compilerPath = await resolveCompiler(
        document,
        context.extensionPath
      );
      await checkDocument(document, compilerPath, diagnostics);
    } catch (_) {
      diagnostics.delete(document.uri);
    }
  }

  context.subscriptions.push(
    vscode.workspace.onDidSaveTextDocument(checkIfEnabled),
    vscode.workspace.onDidOpenTextDocument(checkIfEnabled),
    vscode.workspace.onDidCloseTextDocument((document) => {
      diagnostics.delete(document.uri);
    })
  );
}

function deactivate() {}

module.exports = {
  activate,
  deactivate
};
