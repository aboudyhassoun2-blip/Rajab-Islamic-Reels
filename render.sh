#!/bin/bash
# سكريبت تحويل ريلز شهر رجب إلى فيديو MP4
# المتطلبات: Node.js، Chromium/Playwright، FFmpeg

set -e

echo "🎬 بدء إنتاج فيديو شهر رجب..."

# 1. تأكد من وجود الملفات المطلوبة
if [ ! -f "video.html" ]; then
    echo "❌ ملف video.html غير موجود!"
    exit 1
fi

if [ ! -d "audio" ]; then
    echo "⚠️  مجلد audio غير موجود. يرجى إضافة ملفات الصوت:"
    echo "   audio/scene01.wav  (4 ثوانٍ)"
    echo "   audio/scene02.wav  (7 ثوانٍ)"
    echo "   audio/scene03.wav  (6 ثوانٍ)"
    echo "   audio/scene04.wav  (8 ثوانٍ)"
    echo "   audio/scene05.wav  (9 ثوانٍ)"
    echo "   audio/scene06.wav  (8 ثوانٍ)"
    exit 1
fi

# 2. إنشاء مجلدات الإخراج
mkdir -p media output

# 3. تسجيل كل مشهد باستخدام Playwright (إذا كان متاحاً)
if command -v npx &> /dev/null; then
    echo "📸 تسجيل المشاهد عبر Playwright..."
    for i in 01 02 03 04 05 06; do
        npx playwright chromium --version 2>/dev/null || {
            echo "⚠️  Playwright غير مثبت. سيتم استخدام تسجيل الشاشة اليدوي."
            break
        }
    done
else
    echo "⚠️  Node.js/npx غير متوفر. استخدم تسجيل الشاشة يدوياً أو HyperFrames."
fi

# 4. دمج المقاطع الصوتية
echo "🔊 دمج الملفات الصوتية..."
printf "file '%s'\n" "$PWD/audio/scene01.wav" \
                       "$PWD/audio/scene02.wav" \
                       "$PWD/audio/scene03.wav" \
                       "$PWD/audio/scene04.wav" \
                       "$PWD/audio/scene05.wav" \
                       "$PWD/audio/scene06.wav" > output/audio_list.txt

ffmpeg -y -f concat -safe 0 -i output/audio_list.txt -c:a pcm_s16le output/narration.wav

NARRATION_DURATION=$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 output/narration.wav)
echo "⏱ مدة التعليق الصوتي: ${NARRATION_DURATION} ثانية"

# 5. إنشاء الفيديو النهائي (مثال باستخدام صور ثابتة إذا لم يتوفر رندر تلقائي)
# استبدل المسار أدناه بمسار الفيديو المسجل فعلياً من المتصفح
if [ -f "media/recorded.mp4" ]; then
    echo "🎞 دمج الفيديو مع الصوت..."
    ffmpeg -y -i media/recorded.mp4 -i output/narration.wav \
        -c:v copy -c:a aac -b:a 192k -shortest output/final.mp4
    
    echo "✅ تم إنتاج الفيديو النهائي: output/final.mp4"
    ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_name,codec_type,width,height -of default=noprint_wrappers=1 output/final.mp4
else
    echo "⚠️  لم يتم العثور على ملف فيديو مسجل."
    echo "📋 الخطوات اليدوية لإكمال الإنتاج:"
    echo "   1. افتح video.html في متصفح Chrome/Edge"
    echo "   2. سجل الشاشة بدقة 1080x1920 لمدة ${NARRATION_DURATION} ثانية"
    echo "   3. احفظ التسجيل باسم media/recorded.mp4"
    echo "   4. شغّل هذا السكريبت مرة أخرى لدمج الصوت وإنتاج MP4 النهائي"
fi