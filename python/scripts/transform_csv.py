from pathlib import Path
import pandas as pd
from sklearn.preprocessing import StandardScaler
from scipy.cluster.hierarchy import linkage
from scipy.spatial.distance import pdist

# Paths
base_dir = Path(__file__).parent.parent
input_csv = base_dir / "data" / "students.csv"
output_csv = base_dir / "output" / "dendrogram_ready.csv"

# Ensure output directory exists
output_csv.parent.mkdir(parents=True, exist_ok=True)

# Load data and limit to first 30 students
df = pd.read_csv(input_csv).head(30)

# Select numeric columns for clustering
features = ['quiz1_marks','quiz2_marks','quiz3_marks','midterm_marks']
X = df[features]

# Normalize features
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

# Hierarchical clustering
dist_matrix = pdist(X_scaled, metric="euclidean")
Z = linkage(dist_matrix, method="ward")

# Convert linkage to DataFrame
df_Z = pd.DataFrame(Z, columns=["cluster1", "cluster2", "distance", "n_samples"])

# Build edges for dendrogram
edges = []
n = df.shape[0]
for i, row in df_Z.iterrows():
    parent = f"node_{n + i}"
    child1 = f"node_{int(row['cluster1'])}" if row['cluster1'] >= n else df.loc[int(row['cluster1']), 'name']
    child2 = f"node_{int(row['cluster2'])}" if row['cluster2'] >= n else df.loc[int(row['cluster2']), 'name']
    edges.append((parent, child1))
    edges.append((parent, child2))

# Save edges to CSV
edges_df = pd.DataFrame(edges, columns=["from", "to"])
edges_df.to_csv(output_csv, index=False)