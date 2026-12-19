PSR.assert_version(">0.24.0");

-- LuaFormatter off
local collections = {
    { name = "Area", constructor = Area },
    { name = "BalancingArea", constructor = BalancingArea },
    { name = "BalancingAreaHydro", constructor = BalancingAreaHydro },
    { name = "BalancingAreaThermal", constructor = BalancingAreaThermal },
    { name = "Battery", constructor = Battery },
    { name = "Bus", constructor = Bus },
    { name = "Circuit", constructor = Circuit },
    { name = "CircuitsSum", constructor = CircuitsSum },
    { name = "ConcentratedSolarPower", constructor = ConcentratedSolarPower },
    { name = "DCLink", constructor = DCLink },
    { name = "Demand", constructor = Demand },
    { name = "DemandSegment", constructor = DemandSegment },
    { name = "EnergyChainDemand", constructor = EnergyChainDemand },
    { name = "EnergyChainDemandSegment", constructor = EnergyChainDemandSegment },
    { name = "EnergyChainNetwork", constructor = EnergyChainNetwork },
    { name = "EnergyChainNode", constructor = EnergyChainNode },
    { name = "EnergyChainProcess", constructor = EnergyChainProcess },
    { name = "EnergyChainProducer", constructor = EnergyChainProducer },
    { name = "EnergyChainStorage", constructor = EnergyChainStorage },
    { name = "EnergyChainTransport", constructor = EnergyChainTransport },
    { name = "ExpansionCapacity", constructor = ExpansionCapacity },
    { name = "ExpansionConstraint", constructor = ExpansionConstraint },
    { name = "ExpansionDecision", constructor = ExpansionDecision },
    { name = "ExpansionProject", constructor = ExpansionProject },
    { name = "FlowController", constructor = FlowController },
    { name = "Fuel", constructor = Fuel },
    { name = "FuelConsumption", constructor = FuelConsumption },
    { name = "FuelContract", constructor = FuelContract },
    { name = "FuelReservoir", constructor = FuelReservoir },
    { name = "GasEmission", constructor = GasEmission },
    { name = "GasNode", constructor = GasNode },
    { name = "HydroGenerator", constructor = HydroGenerator },
    { name = "ThermalGenerator", constructor = ThermalGenerator },
    { name = "RenewableGenerator", constructor = RenewableGenerator },
    { name = "GenerationConstraint", constructor = GenerationConstraint },
    { name = "GenericConstraint", constructor = GenericConstraint },
    { name = "GenericConstraintInterpolation", constructor = GenericConstraintInterpolation },
    { name = "Hydro", constructor = Hydro },
    { name = "HydroGaugingStation", constructor = HydroGaugingStation },
    { name = "Interconnection", constructor = Interconnection },
    { name = "InterconnectionSum", constructor = InterconnectionSum },
    { name = "Load", constructor = Load },
    { name = "Maintenance", constructor = Maintenance },
    { name = "PowerInjection", constructor = PowerInjection },
    { name = "Region", constructor = Region },
    { name = "Renewable", constructor = Renewable },
    { name = "RenewableGaugingStation", constructor = RenewableGaugingStation },
    { name = "ReserveGenerationConstraint", constructor = ReserveGenerationConstraint },
    { name = "ReservoirSet", constructor = ReservoirSet },
    { name = "System", constructor = System },
    { name = "Study", constructor = Study },
    { name = "Thermal", constructor = Thermal },
    { name = "ThermalCombinedCycle", constructor = ThermalCombinedCycle },
};
-- LuaFormatter on

local cases = PSR.studies();

local header = "----------------------------------------------------------------------------------------------------\n";
for case = 1, cases do
    header = header .. "case " .. case .. ": " .. Study(case):path() .. "\n";
end
header = header .. "----------------------------------------------------------------------------------------------------";

local report = Report("Input data");
report:add_header(header);

for _, collection in ipairs(collections) do
    local studies = {};
    for case = 1, cases do
        studies[case] = collection.constructor(case);
    end

    for _, input in ipairs(studies[1]:inputs()) do
        local label = collection.name .. "." .. input;
        local compare = Compare(label);
        local has_values = false;
        for case = 1, cases do
            local data = studies[case][input];
            if data == nil and label == "Thermal.germax_orig" then
                data = studies[case].max_generation;
            end
            assert(data ~= nil, label .. " is not exposed in Lua");
            compare:add(data);
            if data:loaded() then
                has_values = true;
            end
        end
        if has_values then
            report:push(compare);
        end
    end
end

report:save("compare-input-data");
