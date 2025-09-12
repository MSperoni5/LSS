window.addEventListener("message", (event) => {
    switch (event.data.action) {
        case "Show":
            $(".newspaper").show();
            $(".iframe").attr("src", event.data.link);
            break;
    }
});

document.addEventListener("keydown", function (e) {
    if (e.keyCode === 27) {
        $(".newspaper").hide();
        $.post("https://newspapers/Close", JSON.stringify({}));
    }
});