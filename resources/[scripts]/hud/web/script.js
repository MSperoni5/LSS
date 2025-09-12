window.addEventListener("message", (event) => {
    switch (event.data.action) {
        case "Update":
            $(".minimap-raw").css({
                position: "absolute",
                width: "100vw",
                left: "0",
                height: event.data.minimap.height + "px",
                top: event.data.minimap.top + "%",
                display: event.data.hide ? "none" : "block",
            })
            $(".minimap").css({
                position: "absolute",
                width: event.data.minimap.width + "px",
                height: "100%",
                left: event.data.minimap.left + "%",
                top: "0",
                display: event.data.hide ? "none" : "block",
            });
            var left = (event.data.minimap.left / 100) * window.innerWidth;
            left += event.data.minimap.width;
            $(".fuel").css({
                left: left + "px",
                display: (event.data.vehicle && event.data.fuel.termic) ? "block" : "none"
            });
            $(".fuel-progress").css({
                height: event.data.fuel.level + "%"
            });
            $(".battery").css({
                left: left + "px",
                display: (event.data.vehicle && !event.data.fuel.termic) ? "block" : "none"
            });
            $(".battery-progress").css({
                height: event.data.fuel.level + "%"
            });
            $(".speed").css({
                display: event.data.vehicle ? "block" : "none"
            })
            $(".speed").text(event.data.speed + (event.data.metricMeasurements ? " KMH" : " MPH"));
            $(".waypoint").css({
                display: event.data.waypoint.direction ? "block" : "none"
            });
            $("#arrow").attr("class", "fas fa-" + event.data.waypoint.direction);
            $(".distance").text(event.data.waypoint.distance);
            $(".meters").css({
                display: event.data.vehicle ? "block" : "none"
            })
            $(".meters").text(event.data.meters);

            break;
    }
});