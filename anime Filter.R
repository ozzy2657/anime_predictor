---
title: "Untitled"
output: html_document
date: "`r Sys.Date()`"
---

```

knitr::opts_chunk$set(echo = TRUE)
library(tidyverse)
```



## Anime data filer



```{r pressure, echo=FALSE}

 anime <- read_csv("C:/Users/oswal/Downloads/archive (1)/anime.csv")
anime_clean <- anime %>% 
  select(genre, type, episodes, rating, members)
  
  ##removing Na values in dataset
  
anime_clean <- anime_clean %>%
  filter(
    !is.na(rating),
    !is.na(episodes),
    !is.na(members),
    !is.na(genre),
    !is.na(type)
  )

##converting numeric properties
anime_clean$episodes <- as.numeric(anime_clean$episodes)
anime_clean$rating <- as.numeric(anime_clean$rating)
anime_clean$members <- as.numeric(anime_clean$members)

anime_clean <- anime_clean %>%
  drop_na()

##Cnverting type to a factor with levels because Data models work better when categoral data is set as a factor
anime_clean$type <- as.factor(anime_clean$type)

##Because there are alot of genres, I use the pull method to split every categoral data in the genre column in tgroup
all_genres <- anime_clean %>%
  pull(genre) %>%
  str_split(", ")

## flattens the list and turns it into one giant list

all_genres <- unlist(all_genres)

## making sure there is no repition in genres inside the already stored list
unique_genres <- unique(all_genres)

##looping through every genre and making sure to clean colum names dont have spaces.
for (genre in unique_genres) {
col_name <- make.names(genre)


## Creates true and false for columns
anime_clean[[col_name]] <- str_detect(
  anime_clean$genre,
  fixed(genre)
)
}

bad_genres <- c("Hentai", "Yaoi", "Yuri")

anime_clean <- anime_clean %>%
  select(-any_of(bad_genres))

view(anime_clean)


# popularity vs rating baed on the members
ggplot(anime_clean, aes(x = members, y = rating)) +
  geom_point(alpha = 0.3) +
  geom_smooth() +
  labs(title = "Popularity vs Rating")

# Type of anime  vs rating
ggplot(anime_clean, aes(x = type, y = rating)) +
  geom_boxplot(fill = "lightblue")
  labs(title = "Type of anime vs Rating")

# episode count  vs rating
ggplot(anime_clean, aes(x = log(episodes), y = rating)) +
  geom_point(alpha = 0.3) +
  geom_smooth() +
  labs(title = "episode count vs Rating")

# remove raw text columns
model_data <- anime_clean %>%
  select(-genre)

# train model
model <- lm(rating ~ ., data = model_data)

# model summary (shows what matters most)
summary(model)


#Prediction Model

#makes a copy of an existing row
sample_input <- model_data[1, ]

#building my own data frame to simulate a new anime to predict
sample_input <- model_data[1, ]
sample_input$episodes <- 100
sample_input$members <- 150000


predicted_rating <- predict(model, sample_input)
print(predicted_rating)




write.csv(anime_clean, "cleaned_anime.csv", row.names = FALSE)
```

