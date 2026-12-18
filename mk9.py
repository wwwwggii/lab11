import json, os, subprocess
V='/home/ubuntu/viz'
name='第九章课中练习.ipynb'
def md(s): return {"cell_type":"markdown","metadata":{},"source":s.splitlines(keepends=True)}
def code(s): return {"cell_type":"code","execution_count":None,"metadata":{},"outputs":[],"source":s.splitlines(keepends=True)}
cells=[
md("# 第九章课中练习\n## 使用 Pyecharts 绘制常用图表\n\n包含：饼图/圆环图、三维柱形图、桑基图、并行多图、虎扑社区分析实战。"),
code("""# 导入 pyecharts 并配置本地离线 ECharts 资源
from pyecharts import options as opts
from pyecharts.charts import Pie, Bar, Bar3D, Sankey, Parallel, Line, Page
from pyecharts.globals import CurrentConfig
CurrentConfig.ONLINE_HOST = "file:///home/ubuntu/viz/assets/"
print("pyecharts ready")"""),
md("## 1. 绘制饼图或圆环图\n数据：小米150、华为200、荣耀100、魅族60、vivo145、OPPO160"),
code("""pie_data = [("小米", 150), ("华为", 200), ("荣耀", 100), ("魅族", 60), ("vivo", 145), ("OPPO", 160)]
pie = (
    Pie(init_opts=opts.InitOpts(width="650px", height="420px"))
    .add("", pie_data, radius=["30%", "60%"], rosetype="radius")
    .set_global_opts(title_opts=opts.TitleOpts(title="手机品牌销量圆环图", pos_left="center"))
    .set_series_opts(label_opts=opts.LabelOpts(formatter="{b}: {c} ({d}%)"))
)
pie.render_notebook()"""),
md("## 2. 绘制三维柱形图\nx 轴：周一至周日；y 轴：A组~E组；z 轴：数值"),
code("""days = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
groups = ["A组", "B组", "C组", "D组", "E组"]
bar3d_data = [[i, j, (i + 1) * (j + 2) * 6] for i in range(len(days)) for j in range(len(groups))]
bar3d = (
    Bar3D(init_opts=opts.InitOpts(width="700px", height="460px"))
    .add("", bar3d_data,
         xaxis3d_opts=opts.Axis3DOpts(data=days, type_="category"),
         yaxis3d_opts=opts.Axis3DOpts(data=groups, type_="category"),
         zaxis3d_opts=opts.Axis3DOpts(type_="value"))
    .set_global_opts(
        title_opts=opts.TitleOpts(title="各组一周三维柱形图", pos_left="center"),
        visualmap_opts=opts.VisualMapOpts(max_=300, range_color=["#c6e2ff", "#4169E1", "#FF6347"]),
    )
)
bar3d.render_notebook()"""),
md("## 3. 绘制桑基图\n消费者 → 老客户/新客户 → 运动鞋/衬衫/连衣裙/高跟鞋"),
code("""nodes = [{"name": "消费者"}, {"name": "老客户"}, {"name": "新客户"}, {"name": "运动鞋"}, {"name": "衬衫"}, {"name": "连衣裙"}, {"name": "高跟鞋"}]
links = [{"source": "消费者", "target": "老客户", "value": 30},
         {"source": "消费者", "target": "新客户", "value": 20},
         {"source": "老客户", "target": "运动鞋", "value": 10},
         {"source": "老客户", "target": "衬衫", "value": 20},
         {"source": "新客户", "target": "连衣裙", "value": 10},
         {"source": "新客户", "target": "高跟鞋", "value": 10}]
sankey = (
    Sankey(init_opts=opts.InitOpts(width="700px", height="460px"))
    .add("", nodes, links,
         linestyle_opt=opts.LineStyleOpts(opacity=0.3, curve=0.5),
         label_opts=opts.LabelOpts(position="right"))
    .set_global_opts(title_opts=opts.TitleOpts(title="客户购买流向桑基图", pos_left="center"))
)
sankey.render_notebook()"""),
md("## 4. 并行多图（平行坐标系）\n品牌：小米、荣耀、华为、中兴、魅族、vivo、OPPO；指标 y_a 与 y_b"),
code("""x_data = ["小米", "荣耀", "华为", "中兴", "魅族", "vivo", "OPPO"]
y_a = [107, 36, 102, 91, 51, 113, 45]
y_b = [104, 60, 33, 138, 105, 111, 91]
schema = [
    {"dim": 0, "name": "品牌", "type": "category", "data": x_data},
    {"dim": 1, "name": "指标A"},
    {"dim": 2, "name": "指标B"},
]
parallel_data = [[x_data[i], y_a[i], y_b[i]] for i in range(len(x_data))]
parallel = (
    Parallel(init_opts=opts.InitOpts(width="700px", height="420px"))
    .add_schema(schema=schema)
    .add("各品牌指标", parallel_data, linestyle_opts=opts.LineStyleOpts(width=2))
    .set_global_opts(title_opts=opts.TitleOpts(title="各品牌指标平行坐标图", pos_left="center"))
)
parallel.render_notebook()"""),
md("## 5. 实战演练：虎扑社区分析\n（1）各版块发帖数柱状图；（2）虎扑社区与 NBA 板块 24 小时发帖数折线图"),
code("""data = [('NBA', 232345), ('CBA', 16976), ('国际足球', 44381), ('中国足球', 124),
        ('步行街', 512266), ('游戏电竞', 129065), ('自建板块', 3805), ('运动装备', 35124),
        ('综合体育', 4454), ('虎扑社团', 646), ('站务管理', 34467)]
bar = (
    Bar(init_opts=opts.InitOpts(width="760px", height="420px"))
    .add_xaxis([d[0] for d in data])
    .add_yaxis("发帖数", [d[1] for d in data])
    .set_global_opts(
        title_opts=opts.TitleOpts(title="虎扑社区各版块发帖数", pos_left="center"),
        xaxis_opts=opts.AxisOpts(axislabel_opts=opts.LabelOpts(rotate=-30)),
        yaxis_opts=opts.AxisOpts(name="发帖数"),
        datazoom_opts=[opts.DataZoomOpts()],
    )
)
bar.render_notebook()"""),
code("""time = ['0:00','2:00','4:00','6:00','8:00','10:00','12:00','14:00','16:00','18:00','20:00','22:00']
nbadata = [259, 114, 134, 397, 840, 1577, 1413, 713, 647, 448, 462, 514]
hupudata = [1221, 370, 359, 845, 2270, 3582, 2947, 2215, 2106, 1843, 2045, 2178]
line = (
    Line(init_opts=opts.InitOpts(width="760px", height="420px"))
    .add_xaxis(time)
    .add_yaxis("NBA板块", nbadata, is_smooth=True)
    .add_yaxis("虎扑社区", hupudata, is_smooth=True)
    .set_global_opts(
        title_opts=opts.TitleOpts(title="虎扑社区和NBA板块24小时发帖数", pos_left="center"),
        xaxis_opts=opts.AxisOpts(name="时间"),
        yaxis_opts=opts.AxisOpts(name="发帖数"),
        tooltip_opts=opts.TooltipOpts(trigger="axis"),
    )
)
line.render_notebook()"""),
md("## 小结\n\n- 使用 Pyecharts 完成了圆环图、三维柱形图、桑基图、平行坐标图和虎扑社区发帖分析折线图；\n- 从虎扑数据看，步行街发帖量最高，发帖高峰集中在 8:00–12:00 及晚间时段。"),
]
nb={"cells":cells,"metadata":{"kernelspec":{"display_name":"Python 3","language":"python","name":"python3"},"language_info":{"name":"python"}},"nbformat":4,"nbformat_minor":5}
os.chdir(V)
p=os.path.join(V,name)
json.dump(nb, open(p,'w',encoding='utf-8'), ensure_ascii=False, indent=1)
print('created', p)
r=subprocess.run(['/opt/conda/bin/jupyter','nbconvert','--to','notebook','--execute','--inplace',p], cwd=V, capture_output=True, text=True)
print('exec rc', r.returncode); print(r.stderr[-400:])
r2=subprocess.run(['/opt/conda/bin/jupyter','nbconvert','--to','html',p,'--output','chapter9_test'], cwd=V, capture_output=True, text=True)
print('html rc', r2.returncode, r2.stderr[-200:])
print('files:', os.path.exists(os.path.join(V,'chapter9_test.html')), os.path.exists(p))
