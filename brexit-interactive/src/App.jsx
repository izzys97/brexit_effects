function App() {
  const headline = "Did Brexit Change London's Economic Trajectory?"
  const subtitle = "Using synthetic control analysis we create a counterfactual for London from donor cities to estimate the effect of Brexit."
  const author = "By: Isabella Sachs"

const data = [
  {year: 2015, gdpGrowth: 2.1},
  {year: 2016, gdpGrowth: 1.8},
  {year: 2017, gdpGrowth: 1.5},
  {year: 2018, gdpGrowth: 1.2},
  {year: 2019, gdpGrowth: 1.0},
  {year: 2020, gdpGrowth: -9.8},
  {year: 2021, gdpGrowth: 7.5},
]

return(
  <div>
    <h1>{headline}</h1>
    <p>{subtitle}</p>
    <p>{author}</p>
    
    <h2>Years and illustrative GDP growth in our analysis</h2>
    {data.map((observation) => (
      <p key={observation.year}>
        {observation.year}: {observation.gdpGrowth}%
      </p>
    ))}
  </div>
)
}

export default App