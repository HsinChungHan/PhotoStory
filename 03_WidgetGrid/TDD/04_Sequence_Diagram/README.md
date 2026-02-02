# 04. Sequence Diagram - 序列圖

## 目錄

- [01_drag_drop_flow.md](./01_drag_drop_flow.md) - 拖放定位流程
- [02_add_widget_flow.md](./02_add_widget_flow.md) - 添加 Widget 流程
- [03_resize_widget_flow.md](./03_resize_widget_flow.md) - 調整尺寸流程
- [04_hide_show_flow.md](./04_hide_show_flow.md) - 隱藏/顯示流程

---

## 核心流程總覽

| 流程 | 觸發方式 | 主要參與者 |
|------|----------|------------|
| 拖放定位 | 長按 Widget → 拖動 | WidgetGridView, DragDropManager, GridLayoutManager |
| 添加 Widget | 點擊 [+添加] | WidgetGridView, GridLayoutManager |
| 調整尺寸 | 選擇新尺寸 | WidgetGridView, GridLayoutManager |
| 隱藏/顯示 | 點擊 👁️ | WidgetGridView, GridLayoutManager |
