# Libraries
library(ggraph)
library(igraph)
library(tidyverse)
library(RColorBrewer)

# Load edges
edges <- read.csv("../python/output/dendrogram_ready.csv", stringsAsFactors = FALSE)

# Create vertices
vertices <- data.frame(name = unique(c(edges$from, edges$to)))
vertices$value <- runif(nrow(vertices))
vertices$group <- edges$from[match(vertices$name, edges$to)]

# Leaf angles
vertices$id <- NA
leaves <- which(is.na(match(vertices$name, edges$from)))
nleaves <- length(leaves)
vertices$id[leaves] <- seq_len(nleaves)
vertices$angle <- 90 - 360 * vertices$id / nleaves
vertices$hjust <- ifelse(vertices$angle < -90, 1, 0)
vertices$angle <- ifelse(vertices$angle < -90, vertices$angle + 180, vertices$angle)

# Graph
mygraph <- graph_from_data_frame(edges, vertices = vertices)

# Plot
p <- ggraph(mygraph, layout = 'dendrogram', circular = TRUE) + 
  geom_edge_diagonal(colour = "grey") +
  geom_node_text(aes(x = x*1.15, y = y*1.15, filter = leaf, label = name,
                     angle = angle, hjust = hjust, colour = group), size = 2.7) +
  geom_node_point(aes(filter = leaf, x = x*1.07, y = y*1.07, colour = group, size = value), alpha = 0.2) +
  scale_colour_manual(values = rep(brewer.pal(9, "Paired"), 30)) +
  scale_size_continuous(range = c(0.1, 10)) +
  theme_void() +
  theme(legend.position = "none", plot.margin = unit(c(0,0,0,0), "cm")) +
  expand_limits(x = c(-1.3, 1.3), y = c(-1.3, 1.3))

# Save
ggsave("output/dendrogram.png", plot = p, width = 8, height = 8, dpi = 300)