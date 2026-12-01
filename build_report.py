from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

OUT = r"C:\Users\elakk\OneDrive\Documents\ChatGPT\python\ecommerce_sql_project\Ecommerce_SQL_Analytics_Project_Report_Final.docx"
NAVY, BLUE, TEAL = "17324D", "246B8E", "168C8C"
PALE, PALE2, INK, MUTED, WHITE = "EAF3F6", "F3F6F8", "243746", "607482", "FFFFFF"

doc = Document()
sec = doc.sections[0]
sec.page_width, sec.page_height = Inches(8.27), Inches(11.69)
sec.top_margin, sec.bottom_margin = Inches(0.66), Inches(0.62)
sec.left_margin = sec.right_margin = Inches(0.72)

styles = doc.styles
normal = styles["Normal"]
normal.font.name, normal.font.size = "Aptos", Pt(9.5)
normal.font.color.rgb = RGBColor.from_string(INK)
normal.paragraph_format.space_after = Pt(5)
normal.paragraph_format.line_spacing = 1.08
for name, size, color in [("Heading 1", 18, NAVY), ("Heading 2", 12, BLUE), ("Heading 3", 10, TEAL)]:
    st = styles[name]
    st.font.name, st.font.size, st.font.bold = "Aptos Display", Pt(size), True
    st.font.color.rgb = RGBColor.from_string(color)
    st.paragraph_format.space_before = Pt(8 if name != "Heading 1" else 0)
    st.paragraph_format.space_after = Pt(4)
    st.paragraph_format.keep_with_next = True
styles["Title"].font.name = "Aptos Display"
styles["Title"].font.size = Pt(29)
styles["Title"].font.bold = True
styles["Title"].font.color.rgb = RGBColor.from_string("101820")
styles["Title"].paragraph_format.space_after = Pt(4)
title_ppr = styles["Title"]._element.get_or_add_pPr()
title_border = title_ppr.find(qn("w:pBdr"))
if title_border is not None:
    title_ppr.remove(title_border)

def shade(cell, fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:fill"), fill)
    tc_pr.append(shd)

def margins(cell, top=90, start=100, bottom=90, end=100):
    tc_pr = cell._tc.get_or_add_tcPr()
    mar = tc_pr.first_child_found_in("w:tcMar")
    if mar is None:
        mar = OxmlElement("w:tcMar")
        tc_pr.append(mar)
    for key, value in (("top", top), ("start", start), ("bottom", bottom), ("end", end)):
        node = mar.find(qn("w:" + key))
        if node is None:
            node = OxmlElement("w:" + key)
            mar.append(node)
        node.set(qn("w:w"), str(value))
        node.set(qn("w:type"), "dxa")

def repeat_header(row):
    tr_pr = row._tr.get_or_add_trPr()
    flag = OxmlElement("w:tblHeader")
    flag.set(qn("w:val"), "true")
    tr_pr.append(flag)

def set_text(cell, text, bold=False, color=INK, size=8.5, align=None):
    cell.text = ""
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    if align is not None:
        p.alignment = align
    r = p.add_run(str(text))
    r.bold = bold
    r.font.name, r.font.size = "Aptos", Pt(size)
    r.font.color.rgb = RGBColor.from_string(color)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
    margins(cell)

def style_table(table, widths=None, header=True):
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    if widths:
        for row in table.rows:
            for i, width in enumerate(widths):
                row.cells[i].width = Inches(width)
    for ri, row in enumerate(table.rows):
        if ri == 0 and header:
            repeat_header(row)
            for cell in row.cells:
                shade(cell, NAVY)
                for p in cell.paragraphs:
                    for run in p.runs:
                        run.font.color.rgb = RGBColor.from_string(WHITE)
                        run.bold = True
        elif ri == 0 and not header:
            continue
        elif ri % 2 == 0:
            for cell in row.cells:
                shade(cell, PALE2)

def bullet(text):
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.left_indent = Inches(0.2)
    p.paragraph_format.first_line_indent = Inches(-0.13)
    p.paragraph_format.space_after = Pt(2.5)
    p.add_run(text)

def callout(label, text, fill=PALE):
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    table.columns[0].width = Inches(6.82)
    cell = table.cell(0, 0)
    shade(cell, fill)
    margins(cell, top=135, start=175, bottom=135, end=175)
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(0)
    a = p.add_run(label + "  ")
    a.bold = True
    a.font.color.rgb = RGBColor.from_string(TEAL)
    a.font.size = Pt(9.5)
    b = p.add_run(text)
    b.font.color.rgb = RGBColor.from_string(INK)
    b.font.size = Pt(9.5)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)

# Header and page number footer
header = sec.header.paragraphs[0]
header.alignment = WD_ALIGN_PARAGRAPH.RIGHT
header.paragraph_format.space_after = Pt(0)
hr = header.add_run("E-COMMERCE SQL ANALYTICS  |  PROJECT REPORT")
hr.font.name, hr.font.size, hr.font.bold = "Aptos", Pt(8), True
hr.font.color.rgb = RGBColor.from_string(MUTED)
footer = sec.footer.paragraphs[0]
footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
fr = footer.add_run("SQL Analytics Project  |  ")
fr.font.name, fr.font.size = "Aptos", Pt(8)
fr.font.color.rgb = RGBColor.from_string(MUTED)
fld = OxmlElement("w:fldSimple")
fld.set(qn("w:instr"), "PAGE")
footer._p.append(fld)

# PAGE 1 — Executive summary
p = doc.add_paragraph()
p.paragraph_format.space_before = Pt(18)
p.paragraph_format.space_after = Pt(2)
r = p.add_run("PORTFOLIO PROJECT  /  MYSQL")
r.bold = True
r.font.size = Pt(9)
r.font.color.rgb = RGBColor.from_string(TEAL)
p = doc.add_paragraph(style="Title")
p.add_run("E-commerce SQL Analytics")
p = doc.add_paragraph()
p.paragraph_format.space_after = Pt(12)
r = p.add_run("A relational analysis of sales, customers, payments, returns, and delivery performance")
r.font.name, r.font.size = "Aptos", Pt(12)
r.font.color.rgb = RGBColor.from_string(MUTED)

doc.add_heading("Executive summary", level=1)
doc.add_paragraph(
    "This project uses a reproducible synthetic dataset modeled on an Indian online retailer to answer practical business questions with MySQL. Six linked tables hold 526,824 records spanning customers, products, orders, order lines, payments, and returns. The analysis applies relational joins, aggregations, common table expressions, window functions, views, and data quality checks."
)
doc.add_paragraph(
    "The customer segmentation analysis found 24,435 customers with at least one delivered order. The largest RFM segment is Needs re-engagement, with 8,180 customers (33.5%). High-value active customers number 6,153 and have the highest average spend at 80,627.39 in the dataset's currency units. Relationship checks returned zero orphan records, and the order-total reconciliation query returned no mismatches."
)
doc.add_heading("Project at a glance", level=2)
t = doc.add_table(rows=2, cols=4)
for i, (value, label) in enumerate([
    ("526,824", "synthetic records"),
    ("6", "relational tables"),
    ("24,435", "customers with delivered orders"),
    ("0", "relationship issues found"),
]):
    c = t.cell(0, i)
    shade(c, NAVY)
    set_text(c, value, bold=True, color=WHITE, size=16, align=WD_ALIGN_PARAGRAPH.CENTER)
    c = t.cell(1, i)
    shade(c, PALE)
    set_text(c, label, color=INK, size=8, align=WD_ALIGN_PARAGRAPH.CENTER)
style_table(t, widths=[1.7, 1.7, 1.7, 1.7], header=False)
doc.add_heading("Business questions", level=2)
bullet("Which customers and products contribute most to delivered sales?")
bullet("How do monthly sales, payment failures, returns, and cancellations vary?")
bullet("Which customer groups need retention or re-engagement?")
callout("Main takeaway", "The largest identified opportunity is re-engagement: one third of analyzed purchasers fall into the Needs re-engagement segment. Protecting the high-value active segment is a parallel retention priority.")

# PAGE 2 — Dataset and method
doc.add_page_break()
doc.add_heading("Dataset and relational design", level=1)
doc.add_paragraph(
    "The dataset covers January 2024 through December 2025 and was generated with a fixed random seed so it can be reproduced. It is synthetic; names and example.com email addresses are placeholders and do not represent real customers."
)
data = [
    ("customers", "25,000", "Customer profile, location, signup date, loyalty tier"),
    ("products", "1,500", "Product catalog, category, brand, price, stock"),
    ("orders", "120,000", "Order date, status, shipping location, order total"),
    ("order_items", "250,820", "Products and quantities within each order"),
    ("payments", "120,000", "Payment method, amount, transaction status"),
    ("returns", "9,504", "Returned product, reason, and resolution"),
]
t = doc.add_table(rows=1, cols=3)
for i, h in enumerate(["Table", "Rows", "Business content"]):
    set_text(t.rows[0].cells[i], h, bold=True, color=WHITE)
for row in data:
    cells = t.add_row().cells
    for i, value in enumerate(row):
        set_text(cells[i], value, size=8.2)
style_table(t, widths=[1.35, 1.0, 4.05])
doc.add_heading("Table relationships", level=2)
bullet("customers.customer_id → orders.customer_id")
bullet("orders.order_id → order_items.order_id and payments.order_id")
bullet("products.product_id → order_items.product_id and returns.product_id")
bullet("orders.order_id → returns.order_id")
doc.add_heading("SQL methods used", level=2)
methods = [
    ("Relational analysis", "INNER JOIN and LEFT JOIN across customer, order, item, product, payment, and return data"),
    ("Business metrics", "GROUP BY, CASE, subqueries, and date functions for revenue, status, return, delivery, and payment KPIs"),
    ("Advanced SQL", "CTEs, RANK, ROW_NUMBER, NTILE, LAG, and running totals with window functions"),
    ("Reusable and performant SQL", "Views, primary and foreign keys, indexes, and EXPLAIN query-plan review"),
]
t = doc.add_table(rows=1, cols=2)
set_text(t.rows[0].cells[0], "Area", bold=True, color=WHITE)
set_text(t.rows[0].cells[1], "Techniques", bold=True, color=WHITE)
for a, b in methods:
    cells = t.add_row().cells
    set_text(cells[0], a, bold=True, size=8.2)
    set_text(cells[1], b, size=8.2)
style_table(t, widths=[1.7, 4.7])
doc.add_heading("Analysis coverage", level=2)
doc.add_paragraph(
    "The query set includes monthly revenue and growth, top products and brands, customer lifetime value, repeat purchasing, basket size, discount impact, loyalty-tier performance, order status and cancellation rates, payment failures, returns by category and reason, and delivery time by state."
)

# PAGE 3 — Findings and portfolio summary
doc.add_page_break()
doc.add_heading("Results and recommendations", level=1)
doc.add_paragraph(
    "RFM segmentation groups delivered-order customers using recency, frequency, and monetary value quartiles. The results below are the output shared from the completed MySQL analysis."
)
rfm = [
    ("High-value active", "6,153", "25.2%", "80,627.39"),
    ("Recently active", "6,064", "24.8%", "29,346.23"),
    ("Needs re-engagement", "8,180", "33.5%", "28,882.02"),
    ("Regular", "4,038", "16.5%", "62,930.14"),
]
t = doc.add_table(rows=1, cols=4)
for i, h in enumerate(["Customer segment", "Customers", "Share", "Average spend"]):
    set_text(t.rows[0].cells[i], h, bold=True, color=WHITE, size=8.2)
for row in rfm:
    cells = t.add_row().cells
    for i, value in enumerate(row):
        set_text(cells[i], value, bold=(i == 0), size=8.4)
style_table(t, widths=[2.25, 1.15, 0.9, 2.1])
doc.add_heading("What the results suggest", level=2)
bullet("Needs re-engagement is the largest segment at 8,180 customers (33.5%). A targeted win-back campaign is a practical next action to test.")
bullet("High-value active customers average 80,627.39 in spend. Retention offers and loyalty benefits can focus on this group.")
bullet("Recently active customers form 24.8% of the analyzed base. Cross-sell and repeat-purchase messaging can be evaluated for this segment.")
doc.add_heading("Data quality checks", level=2)
bullet("Relationship validation reported zero orphan links in the checked order, item, payment, and return relationships.")
bullet("The order-total reconciliation query returned no mismatches between order totals and item totals plus shipping fees.")
doc.add_heading("Interpretation notes", level=2)
doc.add_paragraph(
    "The RFM recency calculation uses the latest order date in the dataset as its reference date, rather than today's date. Segment names follow the project's custom scoring rules; Regular is the residual group of combinations that do not meet the other segment conditions. The currency unit is not asserted as a financial reporting currency."
)
doc.add_heading("Portfolio summary", level=2)
callout(
    "Resume-ready description",
    "Built a MySQL e-commerce analytics project on 526K synthetic records across six relational tables. Used multi-table joins, CTEs, window functions, views, and KPI analysis to study sales, customer value, payments, returns, and delivery performance; validated table relationships and order totals.",
    fill="F5F1E8",
)
doc.add_paragraph(
    "Suggested presentation: pair this report with the SQL query file and a dashboard showing monthly revenue, top categories, payment failure rate, and RFM segments."
)

doc.core_properties.title = "E-commerce SQL Analytics Project Report"
doc.core_properties.subject = "MySQL portfolio project using a synthetic e-commerce dataset"
doc.core_properties.author = ""
doc.save(OUT)
print(OUT)
