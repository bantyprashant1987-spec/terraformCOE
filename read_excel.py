import openpyxl

wb = openpyxl.load_workbook('terraformfolderstructure_v1.xlsx')
for sheet in wb.sheetnames:
    print(f'\n=== Sheet: {sheet} ===')
    ws = wb[sheet]
    for row in ws.iter_rows(min_row=1, max_row=ws.max_row, min_col=1, max_col=ws.max_column, values_only=True):
        print(row)
