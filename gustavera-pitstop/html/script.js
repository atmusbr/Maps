const body = document.body
const container = document.getElementById("container")

window.addEventListener("message", function(event) {

    if (event.data.action === "open") {

        body.style.display = "block"

        let floorsDiv = document.getElementById("floors")
        floorsDiv.innerHTML = ""

        event.data.floors.forEach(floor => {

            let btn = document.createElement("button")
            btn.className = "floor-btn"
            btn.innerText = floor.label

            btn.onclick = function() {
                fetch(`https://${GetParentResourceName()}/selectFloor`, {
                    method: "POST",
                    headers: {"Content-Type": "application/json"},
                    body: JSON.stringify({coords: floor.coords})
                })

                closeUI()
            }

            floorsDiv.appendChild(btn)
        })
    }

    if (event.data.action === "close") {
        closeVisual()
    }
})

function closeUI() {

    fetch(`https://${GetParentResourceName()}/close`, {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({})
    })

    closeVisual()
}

function closeVisual() {
    body.style.display = "none"
}
