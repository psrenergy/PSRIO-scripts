PSR.assert_version(">0.16.0");

local hydro = Hydro();

local function add_aggregated_chart(tab, output)
    local label = output .. "_aggregated";

    local ok, data = pcall(hydro.load_or_error, hydro, output);
    if not ok then
        if not tostring(data):find(output .. " not found", 1, true) then error(data) end
        info("No constraint data for " .. output);
        return;
    end
    local total = data
        :aggregate_agents(BY_SUM(), "Total Hydro")
        :aggregate_scenarios(BY_AVERAGE())
        :aggregate_blocks(BY_SUM());
    total:save(label);

    local chart = Chart(output);
    chart:add_line(total);
    tab:push(chart);
end

local tab = Tab("Hydro constraints");
add_aggregated_chart(tab, "volfin_");
add_aggregated_chart(tab, "constraint_max_total_outflow");
add_aggregated_chart(tab, "constraint_min_total_outflow");
add_aggregated_chart(tab, "constraint_min_turbining");
-- to do: irrigation
add_aggregated_chart(tab, "constraint_max_spillage");
add_aggregated_chart(tab, "constraint_min_spillage");
add_aggregated_chart(tab, "constraint_max_target");
add_aggregated_chart(tab, "constraint_min_target");
add_aggregated_chart(tab, "MinBioSpillage");
add_aggregated_chart(tab, "constraint_max_volume");
add_aggregated_chart(tab, "constraint_min_volume");
add_aggregated_chart(tab, "constraint_alert_storage");

local dashboard = Dashboard();
dashboard:push(tab);
dashboard:save("constraints_violation_report");
