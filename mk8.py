import json, os, subprocess, glob
V='/home/ubuntu/viz'
name='第八章章节测验.ipynb'
def md(s): return {"cell_type":"markdown","metadata":{},"source":s.splitlines(keepends=True)}
def code(s): return {"cell_type":"code","execution_count":None,"metadata":{},"outputs":[],"source":s.splitlines(keepends=True)}
cells=[
md("# 第八章章节测验\n## 使用 Seaborn 绘制箱形图\n\n题目要求：\n1. 设置图表主题，风格为 ticks，颜色调色板为 pastel；\n2. 加载 Seaborn 内置数据集 tips；\n3. x 轴代表 day，y 轴代表 total_bill；\n4. 每个星期对应两组图形，分别表示抽烟者（Yes）和不抽烟者（No），颜色分别为 m 和 g。"),
code("# （1）导入库并设置图表主题：风格 ticks，调色板 pastel\nimport seaborn as sns\nimport matplotlib.pyplot as plt\n%matplotlib inline\n\nsns.set_theme(style='ticks', palette='pastel')"),
code("# （2）加载 Seaborn 内置数据集 tips\ntips = sns.load_dataset('tips', data_home='data/seaborn-data')\ntips.head()"),
code("# （3）（4）绘制箱形图：x=day，y=total_bill，按 smoker 分组，颜色分别为 m 和 g\nplt.figure(figsize=(8, 5))\nsns.boxplot(x='day', y='total_bill', hue='smoker', data=tips, palette={'Yes': 'm', 'No': 'g'})\nplt.title('total_bill by day and smoker')\nplt.show()"),
md("## 结果说明\n\n- 主题为 ticks 风格，调色板为 pastel；\n- 横轴 day 为星期（Thur、Fri、Sat、Sun），纵轴 total_bill 为账单金额；\n- 每个星期对应两组箱形图：抽烟者（Yes，颜色 m）与不抽烟者（No，颜色 g）；\n- 从图中可见周末（Sat、Sun）的消费整体高于周四、周五，且不抽烟组与抽烟组的分布存在差异。"),
]
nb={"cells":cells,"metadata":{"kernelspec":{"display_name":"Python 3","language":"python","name":"python3"},"language_info":{"name":"python"}},"nbformat":4,"nbformat_minor":5}
os.chdir(V)
p=os.path.join(V,name)
json.dump(nb, open(p,'w',encoding='utf-8'), ensure_ascii=False, indent=1)
print('created', p)
r=subprocess.run(['/opt/conda/bin/jupyter','nbconvert','--to','notebook','--execute','--inplace',p], cwd=V, capture_output=True, text=True)
print('exec rc', r.returncode); print(r.stderr[-500:])
r2=subprocess.run(['/opt/conda/bin/jupyter','nbconvert','--to','html',p,'--output','chapter8_test'], cwd=V, capture_output=True, text=True)
print('html rc', r2.returncode, r2.stderr[-300:])
print('files:', os.path.exists(os.path.join(V,'chapter8_test.html')), os.path.exists(p))
