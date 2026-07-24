"""Work 28/28 Pro - Sonatrach PDF generator."""
import os
from datetime import date, timedelta
import arabic_reshaper
from bidi.algorithm import get_display
from reportlab.lib.pagesizes import A4
from reportlab.lib import colors
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

DEVELOPER = "SOUDANI.AK...INST"
FONT_DIR = "/home/user/work2828/assets/fonts"

REG_NAME = "Amiri"
BOLD_NAME = "Amiri-Bold"

pdfmetrics.registerFont(TTFont(REG_NAME, os.path.join(FONT_DIR, "Amiri-Regular.ttf")))
pdfmetrics.registerFont(TTFont(BOLD_NAME, os.path.join(FONT_DIR, "Amiri-Bold.ttf")))
print(f"[font] registered: {REG_NAME}+{BOLD_NAME}")

def ar(s):
    return get_display(arabic_reshaper.reshape(s))

ORANGE       = colors.HexColor("#F57C00")
ORANGE_DEEP  = colors.HexColor("#E65100")
ORANGE_PALE  = colors.HexColor("#FFF3E0")
GREEN        = colors.HexColor("#43A047")
GREEN_L      = colors.HexColor("#C8E6C9")
RED          = colors.HexColor("#E53935")
RED_L        = colors.HexColor("#FFCDD2")
YELLOW       = colors.HexColor("#FBC02D")
YELLOW_L     = colors.HexColor("#FFF9C4")
WHITE        = colors.white
GRAY         = colors.HexColor("#616161")
BLACK        = colors.HexColor("#212121")

W, H = A4

def cycle_status(d, start=date(2026, 7, 16), w=28, r=28, starts="rest"):
    cycle = w + r
    diff = (d - start).days
    m = diff % cycle
    if starts == "rest":
        return ("rest", m+1, r) if m < r else ("work", m-r+1, w)
    return ("work", m+1, w) if m < w else ("rest", m-w+1, r)

HOLIDAYS = {
    1: [(1, "رأس السنة الميلادية"), (12, "رأس السنة الأمازيغية")],
    5: [(1, "عيد العمال")],
    7: [(5, "عيد الاستقلال")],
    11: [(1, "عيد الثورة")],
}

def holiday_lookup(d):
    return next((h[1] for h in HOLIDAYS.get(d.month, []) if h[0] == d.day), None)

def header(c):
    c.setFillColor(ORANGE)
    c.rect(0, H-90, W, 90, fill=1, stroke=0)
    c.setFillColor(ORANGE_DEEP)
    c.rect(0, H-90, 22, 90, fill=1, stroke=0)
    # Logo circle
    c.setFillColor(WHITE)
    c.circle(55, H-50, 22, fill=1, stroke=0)
    c.setFillColor(ORANGE)
    c.circle(55, H-50, 18, fill=1, stroke=0)
    c.setFillColor(WHITE)
    c.setFont("Helvetica-Bold", 18)
    c.drawCentredString(55, H-56, "28")
    # Brand
    c.setFillColor(WHITE)
    c.setFont("Helvetica-Bold", 16); c.drawString(95, H-40, "SONATRACH")
    c.setFont("Helvetica-Bold", 11); c.drawString(95, H-58, "WORK 28/28 PRO")
    # Developer (top right - visible all the time)
    c.setFillColor(ORANGE_PALE)
    c.setFont("Helvetica-Bold", 12); c.drawRightString(W-25, H-40, DEVELOPER)
    c.setFont("Helvetica", 9); c.drawRightString(W-25, H-58, "Shift Calendar System")

def footer(c, page, total):
    c.setFillColor(ORANGE_PALE)
    c.rect(0, 0, W, 40, fill=1, stroke=0)
    c.setFillColor(ORANGE)
    c.rect(0, 40, W, 2.5, fill=1, stroke=0)
    # Developer footer LEFT
    c.setFillColor(ORANGE_DEEP)
    c.setFont("Helvetica-Bold", 12); c.drawString(28, 16, DEVELOPER)
    # Page num right
    c.setFillColor(GRAY)
    c.setFont("Helvetica", 9)
    c.drawRightString(W-28, 22, f"SONATRACH  ·  Work 28/28 Pro  ·  Page {page} / {total}")
    c.setFont("Helvetica", 7)
    c.drawCentredString(W/2, 8,
        f"Developed by {DEVELOPER}  ·  © 2026 Sonatrach  ·  Cycle starts 16/07/2026")

def page_dashboard(c, today):
    header(c)
    # Title
    c.setFillColor(ORANGE_DEEP)
    c.setFont(BOLD_NAME, 26); c.drawRightString(W-40, H-130, ar("رزنامة العمل السنوية"))
    c.setFont(BOLD_NAME, 14); c.setFillColor(GRAY)
    c.drawRightString(W-40, H-160, ar("Système 28/28 - بدء الدورة: 16 جويلية 2026"))
    # Greeting box (left LTR)
    c.setFillColor(ORANGE_PALE)
    c.rect(40, H-220, 200, 45, fill=1, stroke=0)
    c.setFillColor(ORANGE)
    c.rect(40, H-220, 6, 45, fill=1, stroke=0)
    c.setFont(REG_NAME, 12); c.setFillColor(GRAY)
    c.drawString(60, H-188, ar("مرحبا،"))
    c.setFont(BOLD_NAME, 16); c.setFillColor(BLACK)
    c.drawString(60, H-210, "SOUDANI.AK...INST")

    # Status card (right RTL)
    cx, cy, cw, ch = W-260, H-300, 220, 110
    status, idx, tot = cycle_status(today)
    main = GREEN if status=="work" else RED
    light = GREEN_L if status=="work" else RED_L
    c.setFillColor(light)
    c.roundRect(cx, cy, cw, ch, 6, fill=1, stroke=0)
    c.setFillColor(main)
    c.rect(cx, cy, 6, ch, fill=1, stroke=0)
    c.setFillColor(main)
    c.roundRect(cx+14, cy+ch-22, 160, 18, 4, fill=1, stroke=0)
    c.setFillColor(WHITE)
    c.setFont(BOLD_NAME, 13)
    c.drawRightString(cx+170, cy+ch-16, ar("🟢 في العمل" if status=="work" else "🔴 في العطلة"))
    c.setFillColor(GRAY)
    c.setFont(REG_NAME, 10)
    c.drawRightString(cx+cw-12, cy+ch-32, ar("الأيام المتبقية"))
    c.setFillColor(main)
    c.setFont("Helvetica-Bold", 46)
    c.drawRightString(cx+cw-12, cy+22, f"{tot-idx+1}")
    c.setFont(BOLD_NAME, 14)
    c.drawRightString(cx+cw-70, cy+30, ar("يوم"))
    # progress
    bar_y = cy+8
    bar_w = cw-30
    c.setFillColor(colors.HexColor("#E0E0E0"))
    c.roundRect(cx+15, bar_y, bar_w, 4, 2, fill=1, stroke=0)
    c.setFillColor(main)
    c.roundRect(cx+15, bar_y, bar_w*(idx/tot), 4, 2, fill=1, stroke=0)

    # Next phase card (RTL)
    nx, ny, nw, nh = W/2+20, H-330, W/2-60, 50
    c.setFillColor(ORANGE_PALE)
    c.roundRect(nx, ny, nw, nh, 6, fill=1, stroke=0)
    c.setFillColor(ORANGE)
    c.rect(nx, ny, 6, nh, fill=1, stroke=0)
    next_p = "work" if status=="rest" else "rest"
    next_d = today + timedelta(days=(tot-idx+1))
    c.setFont(BOLD_NAME, 13); c.setFillColor(BLACK)
    c.drawRightString(nx+nw-12, ny+nh-18, ar("العودة للعمل" if next_p=="work" else "بداية العطلة"))
    c.setFont(BOLD_NAME, 16); c.setFillColor(ORANGE_DEEP)
    c.drawRightString(nx+nw-12, ny+8, next_d.strftime("%d/%m/%Y"))
    c.setFillColor(ORANGE); c.roundRect(15, ny+8, 110, 22, 4, fill=1, stroke=0)
    c.setFillColor(WHITE); c.setFont(BOLD_NAME, 11)
    c.drawCentredString(70, ny+12, ar(f"خلال {tot-idx+1} يوم"))

    # Stats
    cy2 = ny - 80
    cw2 = (W-80-20)/3
    for i,(lbl,val,c1,c2) in enumerate([
        ("أيام العمل","28",GREEN,GREEN_L),
        ("أيام العطلة","28",RED,RED_L),
        ("الدورة الكاملة","56",ORANGE_DEEP,ORANGE_PALE),
    ]):
        x = 40 + i*(cw2+10)
        c.setFillColor(c2); c.roundRect(x, cy2, cw2, 60, 6, fill=1, stroke=0)
        c.setFillColor(c1); c.setFont("Helvetica-Bold", 26)
        c.drawCentredString(x+cw2/2, cy2+25, val)
        c.setFillColor(GRAY); c.setFont(BOLD_NAME, 11)
        c.drawCentredString(x+cw2/2, cy2+10, ar(lbl))

    # Mini checklist
    cy3 = cy2 - 70
    c.setFillColor(WHITE); c.setStrokeColor(ORANGE); c.setLineWidth(1)
    c.roundRect(40, cy3, W-80, 60, 4, fill=1, stroke=1)
    c.setFillColor(ORANGE_DEEP); c.setFont(BOLD_NAME, 12)
    c.drawRightString(W-60, cy3+43, ar("قائمة التحقق من الفترة الحالية:"))
    c.setFont(REG_NAME, 11); c.setFillColor(BLACK)
    c.drawRightString(W-60, cy3+25, ar(f"✓ عدد أيام الفترة: {tot}"))
    c.drawRightString(W-60, cy3+8, ar(f"✓ رقم اليوم الحالي: {idx} من {tot}"))

def page_month(c, year, month):
    header(c)
    c.setFillColor(ORANGE_DEEP)
    c.setFont(BOLD_NAME, 28)
    month_ar = ["يناير","فبراير","مارس","أفريل","ماي","جوان",
                "جويلية","أوت","سبتمبر","أكتوبر","نوفمبر","ديسمبر"][month-1]
    c.drawRightString(W-40, H-135, ar(f"{month_ar} {year}"))
    c.setFont(REG_NAME, 13); c.setFillColor(GRAY)
    c.drawRightString(W-40, H-160, ar("Sonatrach - نظام 28/28"))

    # Grid setup
    cols = 8
    grid_top = H-180
    grid_w = W-80
    grid_left = 40
    row_h = 28

    c.setFillColor(ORANGE); c.rect(grid_left, grid_top-26, grid_w, 26, fill=1, stroke=0)
    headers = [""] + ["الأحد","الإثنين","الثلاثاء","الأربعاء","الخميس","الجمعة","السبت"]
    cw = grid_w/cols
    for i, lbl in enumerate(headers):
        if i == 0: continue
        c.setFillColor(WHITE); c.setFont(BOLD_NAME, 11)
        c.drawCentredString(grid_left+(i-0.5)*cw, grid_top-22, ar(lbl))

    # rows
    first = date(year, month, 1)
    start_wd = (first.weekday()+1) % 7
    if month == 12:
        end = date(year+1, 1, 1) - timedelta(days=1)
    else:
        end = date(year, month+1, 1) - timedelta(days=1)
    cur = first - timedelta(days=start_wd)
    y = grid_top - 26 - row_h
    for week in range(6):
        # week-header (ISO/letters on first col)
        c.setFillColor(ORANGE_PALE); c.rect(grid_left, y, cw, row_h, fill=1, stroke=0)
        c.setStrokeColor(colors.HexColor("#EEEEEE")); c.setLineWidth(0.5)
        c.rect(grid_left, y, grid_w, row_h, fill=0, stroke=1)
        c.setFillColor(ORANGE_DEEP); c.setFont(BOLD_NAME, 9)
        c.drawCentredString(grid_left+cw/2, y+row_h/2-3, f"S{week+1}")
        for i in range(7):
            d = cur
            x = grid_left + (i+1)*cw
            in_m = d.month == month
            st = cycle_status(d)[0]
            h_name = holiday_lookup(d)
            if h_name and in_m:
                bg = YELLOW_L; fg = colors.HexColor("#F57F17")
            elif st=="work":
                bg = GREEN_L; fg = GREEN
            else:
                bg = RED_L; fg = RED
            if not in_m:
                bg = colors.HexColor("#FAFAFA"); fg = colors.HexColor("#CCC")
            c.setFillColor(bg); c.rect(x, y, cw, row_h, fill=1, stroke=0)
            c.setStrokeColor(colors.HexColor("#E0E0E0"))
            c.rect(x, y, cw, row_h, fill=0, stroke=1)
            c.setFillColor(fg)
            c.setFont("Helvetica-Bold" if in_m else "Helvetica", 11)
            c.drawCentredString(x+cw/2, y+row_h/2-4, str(d.day))
            if in_m:
                # status dot
                dc = GREEN if st=="work" else RED
                c.setFillColor(dc)
                c.circle(x+cw-7, y+5, 1.2, fill=1, stroke=0)
                if h_name:
                    c.setFillColor(colors.HexColor("#F57F17"))
                    c.setFont(BOLD_NAME, 7)
                    txt = ar(h_name)
                    # truncate to fit
                    if len(txt) > 14:
                        txt = txt[:13] + "…"
                    c.drawCentredString(x+cw/2, y+row_h-9, txt)
            cur += timedelta(days=1)
        y -= row_h
        if cur > end and week >= 4:
            break

    # Legend at bottom (above the footer band)
    leg_y = 65
    items = [
        (GREEN,  GREEN_L,  ar("عمل")),
        (RED,    RED_L,    ar("عطلة")),
        (colors.HexColor("#F57F17"), YELLOW_L, ar("مناسبة / عيد")),
    ]
    spacing = (W-80)/3
    for i, (fg, bg, txt) in enumerate(items):
        x = 40 + i*spacing
        c.setFillColor(bg); c.rect(x, leg_y, 14, 14, fill=1, stroke=0)
        c.setFillColor(fg); c.setFont(BOLD_NAME, 11)
        c.drawString(x+20, leg_y+2, txt)
    c.setFillColor(ORANGE_DEEP); c.setFont(BOLD_NAME, 11)
    c.drawRightString(W-40, leg_y+2, ar("⚙️ نظام 28/28 · تطوير SOUDANI.AK...INST"))

# ============ Build PDF ============
out = "/home/user/work2828/sample_calendar.pdf"
c = canvas.Canvas(out, pagesize=A4)

def page_break():
    c.showPage()

# Page 1: Dashboard
page_dashboard(c, date(2026, 7, 24))
page_break()
# Pages 2..8: months Jul 2026 -> Jun 2027
y, m = 2026, 7
for _ in range(12):
    page_month(c, y, m)
    if _ < 11:
        page_break()
    m += 1
    if m > 12:
        m = 1; y += 1

# Apply footer on every page after the final content
total_pages = 13  # 1 dashboard + 12 months
c.setPageCompression(0)
# Draw footer on the current page (last one)
footer(c, total_pages, total_pages)
c.save()
print(f"[ok] PDF: {out}  size={os.path.getsize(out)} bytes  pages={total_pages}")
