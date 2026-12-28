#!/bin/sh
set -eu
cd "$(dirname "$0")"
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
arch=${ARCH:-$(uname -m)}
case $arch in aarch64) arch=arm64;; esac
# On Windows, run this from Git Bash with cl and ml64 on the PATH.
case $(uname -s) in
    MINGW*|MSYS*)
        platform=windows
        d=$(cygpath -m "$d")
        # Paths are native from here on, so Git Bash must not rewrite arguments.
        export MSYS2_ARG_CONV_EXCL='*'
        cl -nologo -std:c++17 -utf-8 -EHsc "-Fo$d/sugya.obj" "-Fe$d/sugya.exe" sugya.cpp >&2
        cl -nologo -c -TC -utf-8 "-Fo$d/runtime.obj" runtime.c >&2;;
    *) platform=native; c++ -std=c++17 sugya.cpp -o "$d/sugya";;
esac
link() {
    if [ $platform = windows ]; then
        ml64 -nologo -c -Fo "$3.obj" "$2" >&2
        cl -nologo "-Fe$3.exe" "$3.obj" "$d/runtime.obj" >&2
    elif [ "$(uname -s)" = Darwin ]; then cc -arch "$1" "$2" runtime.c -o "$3"
    else cc "$2" runtime.c -o "$3"; fi
}
run() {
    "$d/sugya" "$1" ${OPT:-} --platform $platform --arch "$arch" > "$d/program.s"
    link "$arch" "$d/program.s" "$d/program"
    status=0
    "$d/program" > "$d/output" || status=$?
    tr -d '\r' < "$d/output"
    return $status
}
test "$(run examples/factorial.sugya)" = 120
cat > "$d/check" <<'END'
יהא א = -2
כל כמה ד א < 2
    אי א != 0
        תא שמע(א + 2 * (3 + 1))
    הדרן
    א = א + 1
הדרן
END
test "$(run "$d/check")" = '6
7
9'
for bad in 'תא שמע(חסר)' 'אי 1 == 1' 'יהא א = (2' 'הדרן'; do
    echo "$bad" > "$d/check"
    if "$d/sugya" "$d/check" 2>"$d/error"; then exit 1; fi
    grep -q קשיא "$d/error"
done
test "$(run examples/functions.sugya)" = '30
120'
cat > "$d/check" <<'END'
תא שמע(ח(ח(2,3),ח(4,7)))
מהלך ח(א,ב)
    הדר א - ב
הדרן
END
test "$(run "$d/check")" = 2
test "$(run examples/hello.sugya)" = 'שלום עולם!
120'
test "$(run examples/loops.sugya)" = '1
3
4'
echo 'תא שמע("100% #")' > "$d/text"
test "$(run "$d/text")" = '100% #'
echo 'ואי לאו' > "$d/check"
if "$d/sugya" "$d/check" 2>/dev/null; then exit 1; fi
cat > "$d/check" <<'END'
תא שמע(-17 / 5)
תא שמע(-17 % 5)
תא שמע(לאו && 5 / 0)
תא שמע(אין || 7 / 0)
תא שמע(!לאו && 3 + 2 * 3 == 9)
תא שמע(2 * בעי())
END
test "$(echo 4 | run "$d/check")" = '-3
-2
0
1
1
8'
test "$(printf '17\n5\n' | run examples/divide.sugya | tail -2)" = '3
2'
test "$(printf '17\n0\n' | run examples/divide.sugya | tail -1)" = 'אין לחלק באפס'
for expr in '1 / 0' 'בעי()' '(-9223372036854775807 - 1) / -1'; do
    echo "תא שמע($expr)" > "$d/check"
    if echo abc | run "$d/check" 2>"$d/error"; then exit 1; fi
    grep -q קשיא "$d/error"
done
test "$(run examples/words.sugya)" = 'שלמא עלמא
120'
test "$(run examples/operators.sugya)" = '5
1
1
1
1
0
פירושא זימני'
test "$(run examples/concat.sugya)" = 'שלמא אביי
גילי הוא 35
אביי אמר לרבא'
cat > "$d/check" <<'END'
לשנא דארמית
מהלך חשב(נ)
    יהא שם ליהוי ""
    כל כמה ד נ טפי 0
        שם ליהוי שם צרף נ
        נ ליהוי נ בציר 1
    הדרן
    תא שמע(שם)
    הדר נ
הדרן
יהא א ליהוי "אב"
יהא ב ליהוי א
א ליהוי א צרף א
תא שמע(א צרף ב צרף (בציר 7))
תא שמע("x" צרף חשב(3))
תא שמע(12 צרף 34)
END
test "$(run "$d/check")" = 'אבאבאב-7
321
x0
1234'
for bad in 'תא שמע("a" * 2)' 'יהא א = "x" + 1' 'תא שמע("a" == 1)'; do
    echo "$bad" > "$d/check"
    if "$d/sugya" "$d/check" 2>"$d/error"; then exit 1; fi
    grep -q קשיא "$d/error"
done
test "$(run examples/people.sugya)" = 'אביי בן 30
אביי בן 31
רבא בן 40'
test "$(run examples/alias.sugya)" = 'אב
12
12
3'
for bad in 'יהא א ליהוי כלי("א")' 'יהא א ליהוי כלי(3, 1)' 'א.ערך ליהוי "א"' 'א.חסר()'; do
    cat examples/alias.sugya > "$d/check"
    echo "$bad" | sed 's/יהא א/יהא ד/' >> "$d/check"
    if "$d/sugya" "$d/check" 2>"$d/error"; then exit 1; fi
    grep -q קשיא "$d/error"
done
sed "s/מהלך/אמר רב/g" examples/people.sugya > "$d/legacy"
test "$(run "$d/legacy")" = "$(run examples/people.sugya)"
test "$(run examples/blocks.sugya)" = '3
2
אחרון'
cat > "$d/check" <<'END'
לשנא דארמית
מהלך בדיקה(נ)
{
    אי נ { הדר 5 }
    ואי לאו { הדר 2 }
}
תא שמע(בדיקה(0))
תא שמע("{text}") פירושא }
END
test "$(run "$d/check")" = '2
{text}'
for bad in 'אי 1 {' '}' 'אי 1 { הדרן }' 'אי 1 { אי 2 }' 'אי 1 {} ואי לאו {} ואי לאו {}'; do
    echo "$bad" > "$d/check"
    if "$d/sugya" "$d/check" 2>"$d/error"; then exit 1; fi
    grep -q קשיא "$d/error"
done
# Every allocation must be freed exactly once.
balanced() {
    SUGYA_TRACE=1 "$d/program" 2>"$d/output" >/dev/null
    tr -d '\r' < "$d/output" > "$d/trace"
    test "$(grep -c '^new' "$d/trace")" = "$(grep -c '^release.* refs=0$' "$d/trace")"
}
test "$(run examples/nested.sugya)" = 'רבא גר בפומבדיתא
אביי גר במחוזא
אביי גר במחוזא
רבא גר בסורא 7'
balanced
cat > "$d/classes" <<'END'
לשנא דארמית
מינא פנים(מילתא שם, מנינא ערך) {
    מהלך פנים עצמי() { הדר דידי }
    מהלך הוסף(נ, מילתא סוף) {
        דידי.ערך ליהוי דידי.ערך אוסיף נ
        דידי.שם ליהוי דידי.שם צרף סוף
        הדר דידי.ערך
    }
    מהלך מילתא אחרי(נ) { הדר דידי.שם צרף נ }
}
מינא חוץ(פנים תוך, מנינא מזהה) {
    מהלך החלף(מילתא שם) {
        דידי.תוך ליהוי פנים(שם, 0)
        הדר 9
    }
}
מינא עליון(חוץ א, חוץ ב) {
}
מהלך פנים בחר(נ, פנים א, פנים ב) {
    אי נ { הדר א } ואי לאו { הדר ב }
}
מהלך מילתא חזור(מילתא ש, נ) {
    אי נ שוי 0 { הדר "" }
    הדר ש צרף חזור(ש, נ בציר 1)
}
END
cat "$d/classes" - > "$d/check" <<'END'
יהא פ ליהוי פנים("א", 1)
יהא ח ליהוי חוץ(פ, 5)
יהא ע ליהוי עליון(ח, חוץ(פנים("ב", 2), 6))
ע.א.תוך.ערך ליהוי 7
תא שמע(פ.ערך)
ע.ב.תוך.שם ליהוי ע.ב.תוך.שם צרף ע.א.תוך.שם
תא שמע(ע.ב.תוך.שם)
תא שמע(1 אוסיף (2 זימני ע.א.תוך.הוסף(3, "ג")))
תא שמע(פ.עצמי().עצמי().שם)
תא שמע(בחר(0, פ, ע.ב.תוך).ערך)
תא שמע(חזור("אב", 3))
תא שמע(ח.תוך.אחרי(ח.החלף("חדש")))
תא שמע(ח.תוך.שם צרף פ.שם)
בחר(1, פ, פ)
פ.עצמי()
ח ליהוי ע.ב
ע.ב ליהוי ע.א
ע.א ליהוי ע.א
תא שמע(ח.מזהה צרף ע.ב.מזהה)
תא שמע(פנים("זמני", 4).ערך אוסיף פנים("זמני", 4).הוסף(1, ""))
END
test "$(run "$d/check")" = '7
בא
21
אג
2
אבאבאב
אג9
חדשאג
65
9'
balanced
while IFS= read -r bad; do
    { cat "$d/classes"; echo 'יהא פ ליהוי פנים("א", 1)'; echo "$bad"; } > "$d/check"
    if "$d/sugya" "$d/check" >/dev/null 2>"$d/error"; then echo "Accepted: $bad" >&2; exit 1; fi
    grep -q קשיא "$d/error"
done <<'END'
יהא ח ליהוי חוץ(5, 5)
יהא ח ליהוי חוץ(חוץ(פ, 1), 5)
תא שמע(פ)
תא שמע(פ צרף "א")
תא שמע(פ אוסיף 1)
תא שמע(פ.שם.שם)
תא שמע(פ.ערך.הוסף(1, "א"))
תא שמע(בחר(1, פ, "א").ערך)
תא שמע(בחר(1, פ).ערך)
תא שמע(בחר(1, פ, פ, פ).ערך)
פ ליהוי 5
פ.שם ליהוי 5
פ.חסר ליהוי 5
פ.עצמי().ערך ליהוי 5
פ.עצמי().ערך
פ.שם
מינא צומת(צומת הבא) { }
מינא צומת(חסר הבא) { }
מהלך פנים רע() { }
מהלך פנים רע(נ) { אי נ { הדר פנים("", 0) } }
מהלך פנים רע() { כל כמה ד אין { הדר פנים("", 0) } }
מהלך פנים רע() { הדר 5 }
מהלך רע() { הדר "א" }
מהלך חסר רע() { הדר 5 }
מהלך רע(חסר א) { הדר 5 }
END
# Odd and even argument counts, at both stack parities, calling into the runtime.
cat > "$d/check" <<'END'
לשנא דארמית
מהלך חמש_(א, מילתא ב, ג, ד, מילתא ה) {
    תא שמע(א צרף ב צרף ג צרף ד צרף ה)
    הדר ד
}
מהלך שש_(א, ב, ג, ד, ה, ו) {
    תא שמע(א צרף ב צרף ג צרף ד צרף ה צרף ו)
    הדר ו
}
תא שמע(חמש_(1, "ב", 3, 4, "ה"))
תא שמע(1 אוסיף חמש_(1, "ב", 3, 4, "ה"))
תא שמע(שש_(1, 2, 3, 4, 5, 6))
תא שמע(1 אוסיף שש_(1, 2, 3, 4, 5, חמש_(1, "", 3, 4, "")))
END
test "$(run "$d/check")" = '1ב34ה
4
1ב34ה
5
123456
6
134
123454
5'
balanced
# Text longer than an assembler line.
long=$(printf '%0600d' 7)
echo "תא שמע(\"$long\")" > "$d/check"
test "$(run "$d/check")" = "$long"
# Many variables and arguments, wide constants and nested operands.
{
    echo 'מהלך ש(א,ב,ג,ד,ה,ו)'
    echo 'הדר א + 10*ב + 100*ג + 1000*ד + 10000*ה + 100000*ו'
    echo 'הדרן'
    i=0
    while [ $i -lt 600 ]; do echo "יהא v$i = $i"; i=$((i+1)); done
    echo 'יהא t = "א"'
    echo 't = t צרף v599'
    cat <<'END'
v599 = v599 + v31 * v32 - v33
תא שמע(v599)
תא שמע(t)
תא שמע(9223372036854775807)
תא שמע(-9223372036854775807 - 1)
תא שמע(4294967296 + 65536)
תא שמע(ש(1, 2, ש(3,0,0,0,0,0), 4, 5 - (3 - (2 - 1)), 6))
תא שמע(100 - (50 - (20 - (5 - v2))))
תא שמע(-7 % -3)
תא שמע((v1 < v2) + (v2 <= v2) + (v1 > v2) + (v1 >= v2) + (v1 != v2) + (v1 == v2))
תא שמע(9223372036854775807 / -1)
END
} > "$d/check"
test "$(run "$d/check")" = '1558
א599
9223372036854775807
-9223372036854775808
4295032832
634321
67
-1
3
-9223372036854775807'
# The other architecture cannot always run here, but Apple tools can link it.
if [ "$(uname -s)" = Darwin ]; then
    case $arch in arm64) other=x86_64;; *) other=arm64;; esac
    for f in examples/*.sugya tutorials/examples/*.sugya "$d/check"; do
        "$d/sugya" "$f" ${OPT:-} --arch $other > "$d/other.s"
        link $other "$d/other.s" "$d/other"
    done
fi
if "$d/sugya" examples/hello.sugya --arch vax >/dev/null 2>&1; then exit 1; fi
echo "Passed $platform $arch ${OPT:-default}"
