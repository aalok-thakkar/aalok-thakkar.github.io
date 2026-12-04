// Shows a random couplet from the page's quotes data, with a link to
// report the broken link, and changes it every 12 seconds.

const INTERVAL_MS = 12000;

function quoteElement(quote) {
  const poem = document.createElement("div");
  for (const line of quote.lines) {
    poem.append(line, document.createElement("br"));
  }
  poem.append("- " + quote.poet);
  return poem;
}

function reportLink(href) {
  const link = document.createElement("a");
  link.className = "report-button";
  link.href = href;
  link.textContent = "Report a Broken Link";
  return link;
}

function showRandomQuote(container, quotes) {
  const quote = quotes[Math.floor(Math.random() * quotes.length)];
  container.replaceChildren(
    quoteElement(quote),
    document.createElement("br"),
    document.createElement("br"),
    reportLink(container.dataset.report),
  );
}

const container = document.getElementById("quote-container");
const quotes = JSON.parse(document.getElementById("quotes-data").textContent);
showRandomQuote(container, quotes);
setInterval(showRandomQuote, INTERVAL_MS, container, quotes);
