# -*- coding: utf-8 -*-
# Project 11: Feature Engineering on High-School Students Social Data
import os, warnings
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import seaborn as sns
from pandas import cut, qcut
from sklearn.preprocessing import Binarizer, StandardScaler, MinMaxScaler, RobustScaler
from sklearn.preprocessing import OneHotEncoder, LabelEncoder
from sklearn.impute import SimpleImputer
from sklearn.neighbors import LocalOutlierFactor
from sklearn.cluster import KMeans
warnings.filterwarnings("ignore")

HOME = os.path.expanduser("~")
CSV = os.path.join(HOME, "snsdata.csv")
PIC = os.path.join(HOME, "plots")
url = "http://10.90.3.2/HUP/DataMining/2023/07/snsdata.csv"
os.makedirs(PIC, exist_ok=True)

print("=" * 70)
print("[2.1] import packages done")
print("pandas", pd.__version__, "| numpy", np.__version__)

if not os.path.exists(CSV):
    import urllib.request
    print("[2.2] downloading dataset ...")
    urllib.request.urlretrieve(url, CSV)
print("[2.2] dataset:", CSV, os.path.getsize(CSV), "bytes")

data = pd.read_csv(CSV)
data1 = data.copy()
print("[2.2] shape:", data.shape)

print("=" * 70)
print("[2.3] EDA  head(5)")
print(data.head())
print("[2.3] tail(3)")
print(data.tail(3))
print("[2.3] sample(5)")
print(data.sample(5))
print("[2.3] info()")
data.info()
print("[2.3] describe()")
print(data.describe())
print("[2.3] gender value_counts()")
print(data.gender.value_counts())

plt.figure(figsize=(6, 4))
data[["age"]].plot(kind="box", figsize=(6, 4))
plt.title("age boxplot")
plt.savefig(os.path.join(PIC, "p1_age_box.png"), bbox_inches="tight")
plt.close()

print("=" * 70)
print("[2.4] missing values")
print("before:", data.isna().sum().to_dict())
d1 = data.dropna(axis=1, thresh=len(data) * 0.9)
print("[2.4] dropna(axis=1, thresh=0.9*len) kept columns:", d1.shape[1])
d2 = data.dropna()
print("[2.4] dropna() rows left:", d2.shape[0])

imp_mean = SimpleImputer(missing_values=np.nan, strategy="mean")
data["age_imp"] = imp_mean.fit_transform(data[["age"]]).ravel()
imp_mode = SimpleImputer(missing_values=np.nan, strategy="most_frequent")
data["gender_imp"] = imp_mode.fit_transform(data[["gender"]]).ravel()
print("[2.4] after imputation isna().sum():")
print(data.isna().sum())
print("[2.4] age_imp sample:", data["age_imp"].head(3).round(3).tolist())
print("[2.4] gender_imp counts:", data["gender_imp"].value_counts().to_dict())
data["age"] = data["age_imp"]
data["gender"] = data["gender_imp"]

print("=" * 70)
print("[2.5] outliers")
mean_ = data.friends.mean(); std_ = data.friends.std()
print("[2.5] friends mean=%.3f std=%.3f" % (mean_, std_))
keep = data[(data.friends < mean_ + 3 * std_) & (data.friends > mean_ - 3 * std_)]
print("[2.5] rows within 3 sigma:", keep.shape[0], "of", data.shape[0])
data[["age"]].plot(kind="box", figsize=(5, 6))
plt.title("age boxplot")
plt.savefig(os.path.join(PIC, "p2_box_age.png"), bbox_inches="tight")
plt.close()
data[["drunk", "shopping"]].plot(kind="box", figsize=(6, 6))
plt.title("drunk / shopping boxplot")
plt.savefig(os.path.join(PIC, "p3_box_drunk_shopping.png"), bbox_inches="tight")
plt.close()
print("[2.5] boxplots saved: p2_box_age.png, p3_box_drunk_shopping.png")

print("=" * 70)
print("[2.6] standardization")
scaler = StandardScaler(copy=True)
scaler.fit(data[["friends"]])
data["friends_Zstd"] = scaler.transform(data[["friends"]])
print("[2.6] Zstd describe:")
print(data[["friends", "friends_Zstd"]].describe().round(4))

scaler2 = MinMaxScaler(copy=False)
scaler2.fit(data[["friends"]])
data["friends_MM"] = scaler2.transform(data[["friends"]])
print("[2.6] MinMax describe:")
print(data[["friends", "friends_MM"]].describe().round(4))

fig, ax = plt.subplots(1, 2, figsize=(10, 4))
sns.histplot(data["friends"], kde=True, ax=ax[0]); ax[0].set_title("friends original")
sns.histplot(data["friends_Zstd"], kde=True, ax=ax[1]); ax[1].set_title("friends Z-score")
plt.tight_layout(); plt.savefig(os.path.join(PIC, "p4_zscore_compare.png"), bbox_inches="tight"); plt.close()

data[["friends_Zstd"]].plot(kind="hist", bins=25, figsize=(10, 4))
plt.title("friends_Zstd hist(25)")
plt.savefig(os.path.join(PIC, "p5_zstd_hist.png"), bbox_inches="tight"); plt.close()

data[["friends_MM"]].plot(kind="hist", bins=25, figsize=(6, 5))
plt.title("friends_MM hist(25)")
plt.savefig(os.path.join(PIC, "p6_minmax_hist.png"), bbox_inches="tight"); plt.close()
print("[2.6] histograms saved: p4_zscore_compare.png, p5_zstd_hist.png, p6_minmax_hist.png")

print("=" * 70)
print("[2.7] encoding")
data = data1.copy()
data["gender"] = data["gender"].fillna("F")
data["gender"] = data["gender"].map({"F": 0, "M": 1})
print("[2.7] map F->0 M->1, head:")
print(data[["gender"]].head().T)

le = LabelEncoder()
data["gender_le"] = le.fit_transform(data["gender"])
print("[2.7] LabelEncoder classes_:", le.classes_)

df = pd.get_dummies(data, columns=["gender"])
print("[2.7] get_dummies columns:", [c for c in df.columns if c.startswith("gender")])
print(df[[c for c in df.columns if c.startswith("gender")]].head(3))

OHE = OneHotEncoder(sparse_output=False)
data_gender = OHE.fit_transform(data[["gender"]])
print("[2.7] OneHotEncoder shape:", data_gender.shape)
print(data_gender[:5])

print("=" * 70)
print("[2.8] discretization")
Bir = Binarizer(threshold=10)
data["friends_Binarized"] = Bir.fit_transform(data[["friends"]])
print("[2.8] Binarizer(threshold=10) head:")
print(data[["friends", "friends_Binarized"]].head(6))

n = 2
lab2 = ["Friends_Number_Label_" + str(i) for i in range(n)]
d1 = pd.cut(data["friends"], n, labels=lab2)
print("[2.8] pd.cut(2) counts:")
print(d1.value_counts())
d1q = pd.qcut(data["friends"], n, labels=lab2)
print("[2.8] pd.qcut(2) counts:")
print(d1q.value_counts())

data_f = data[["friends"]].copy().dropna()
n = 4
kmodel = KMeans(n_clusters=n, n_init="auto")
kmodel.fit(data_f)
center_ = pd.DataFrame(kmodel.cluster_centers_).sort_values(0)
l_ = center_.rolling(2).mean().iloc[1:]
l_ = [data_f.min()[0]] + list(l_[0]) + [data_f.max()[0]]
print("[2.8] KMeans cluster centers:", center_[0].round(3).tolist())
print("[2.8] cut points:", [round(v, 3) for v in l_])
d2 = pd.cut(data_f["friends"], l_, labels=["friends_0", "friends_1", "friends_2", "friends_3"], include_lowest=True)
print("[2.8] KMeans-based cut counts:")
print(d2.value_counts())
print("[2.8] final columns:", list(data.columns))
print("=" * 70)
print("[DONE] all sections finished, figures in", PIC)
