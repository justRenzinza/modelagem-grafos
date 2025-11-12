
MATCH (n) DETACH DELETE n;

UNWIND range(1,10) AS i
CREATE (:User {id: i, name: "User " + i});

UNWIND [
  "Action","Comedy","Drama","Horror","Romance",
  "Sci-Fi","Fantasy","Documentary","Thriller","Animation"
] AS genre
CREATE (:Genre {name: genre});

UNWIND [
  "Inception","Titanic","Avatar","The Matrix","Interstellar",
  "The Godfather","Joker","Toy Story","Frozen","The Dark Knight"
] AS title
CREATE (:Movie {title: title, releaseYear: 2000 + toInteger(rand()*23)});

UNWIND [
  "Breaking Bad","Stranger Things","The Office","Friends","The Witcher",
  "The Boys","Game of Thrones","Loki","The Crown","House of the Dragon"
] AS title
CREATE (:Series {title: title, firstYear: 2010 + toInteger(rand()*14)});

UNWIND [
  "Leonardo DiCaprio","Bryan Cranston","Millie Bobby Brown","Keanu Reeves",
  "Robert Downey Jr.","Emma Stone","Morgan Freeman","Will Smith","Tom Holland","Natalie Portman"
] AS name
CREATE (:Actor {name: name});

UNWIND [
  "Christopher Nolan","Steven Spielberg","Quentin Tarantino","Ridley Scott",
  "James Cameron","Peter Jackson","Martin Scorsese","Patty Jenkins","Taika Waititi","Greta Gerwig"
] AS name
CREATE (:Director {name: name});

MATCH (m:Movie)
WITH m
MATCH (g:Genre) WITH m, collect(g) AS gs
WITH m, gs[toInteger(rand()*size(gs))] AS g
MERGE (m)-[:IN_GENRE]->(g);

MATCH (s:Series)
WITH s
MATCH (g:Genre) WITH s, collect(g) AS gs
WITH s, gs[toInteger(rand()*size(gs))] AS g
MERGE (s)-[:IN_GENRE]->(g);

MATCH (a:Actor)
CALL {
  WITH a
  MATCH (m:Movie) WITH a, m ORDER BY rand()
  WITH a, collect(m)[0..2] AS picks
  UNWIND picks AS mSel
  MERGE (a)-[:ACTED_IN]->(mSel)
}
CALL {
  WITH a
  MATCH (s:Series) WITH a, s ORDER BY rand()
  WITH a, collect(s)[0] AS sSel
  MERGE (a)-[:ACTED_IN]->(sSel)
}
RETURN count(a);

MATCH (d:Director)
CALL {
  WITH d
  MATCH (m:Movie) WITH d, m ORDER BY rand()
  WITH d, collect(m)[0] AS mSel
  MERGE (d)-[:DIRECTED]->(mSel)
}
CALL {
  WITH d
  MATCH (s:Series) WITH d, s ORDER BY rand()
  WITH d, collect(s)[0] AS sSel
  MERGE (d)-[:DIRECTED]->(sSel)
}
RETURN count(d);

MATCH (u:User)
CALL {
  WITH u
  MATCH (m:Movie) WITH u, m ORDER BY rand()
  WITH u, collect(m)[0..3] AS picks
  UNWIND picks AS mSel
  MERGE (u)-[:WATCHED {rating: round(5 + rand()*5, 1)}]->(mSel)
}
CALL {
  WITH u
  MATCH (s:Series) WITH u, s ORDER BY rand()
  WITH u, collect(s)[0..2] AS picks
  UNWIND picks AS sSel
  MERGE (u)-[:WATCHED {rating: round(5 + rand()*5, 1)}]->(sSel)
}
RETURN count(u);
