// CodeBlock in the browser: copies the code of the block whose button was pressed, and says so
// for a moment.
for (const button of document.querySelectorAll<HTMLButtonElement>("[data-code-block] [data-copy]"))
  button.addEventListener("click", async () => {
    const code = button.closest("[data-code-block]")!.querySelector("pre")!.textContent ?? "";
    try {
      await navigator.clipboard.writeText(code);
      button.textContent = "Copied";
    } catch {
      button.textContent = "Not copied";
    }
    setTimeout(() => (button.textContent = "Copy"), 1500);
  });
