import fitz  # PyMuPDF


#   used to check if a pdf is a two column layout
def is_two_column_pdf(filepath, page_number=0, tolerance=0.1):

    doc = fitz.open(filepath)
    page = doc.load_page(page_number)
    blocks = page.get_text(
        "blocks"
    )  # list of (x0, y0, x1, y1, "text", block_no, block_type)

    width = page.rect.width
    mid_x = width / 2
    left_blocks = 0
    right_blocks = 0

    for b in blocks:
        x0, _, x1, _, text, *_ = b
        if not text.strip():
            continue
        # Allow small overlaps
        if x1 < mid_x * (1 + tolerance):
            left_blocks += 1
        elif x0 > mid_x * (1 - tolerance):
            right_blocks += 1

    total = left_blocks + right_blocks
    if total == 0:
        return False

    ratio = min(left_blocks, right_blocks) / total

    # If both sides have significant content, assume 2 columns
    return ratio > 0.3


# Example use:
filepath = "your_file.pdf"
if is_two_column_pdf(filepath):
    print("Likely a two-column layout.")
else:
    print("Likely a single-column layout.")
