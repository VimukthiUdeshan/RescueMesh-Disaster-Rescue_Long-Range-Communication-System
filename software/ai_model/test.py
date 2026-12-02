import pandas as pd

df = pd.read_csv("data_set/msgs.csv")

print(df["label"].value_counts())
print(df.head())
