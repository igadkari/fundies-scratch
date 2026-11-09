use context dcic2024
# Week 7 Lab: Lists and Trees

data SensorNet:
  | hub(bandwidth :: Number, left :: SensorNet, right :: SensorNet)
  | sensor(rate :: Number)
end

# Example network

sA = sensor(60)
sB = sensor(120)
sC = sensor(45)

hub1 = hub(150, sA, sB)
core = hub(200, hub1, sC)


#Task 1
# Calculates the total load of all sensors in the network.

fun total-load(n :: SensorNet) -> Number:
  doc: "Calculates the total load of all sensors."
  cases (SensorNet) n:
    | sensor(rate) => rate
    | hub(bw, l, r) =>
      total-load(l) + total-load(r)
  end
where:
  total-load(sA) is 60
  total-load(sB) is 120
  total-load(sC) is 45
  total-load(hub1) is 180
  total-load(core) is 225
end


#Task 2
# Checks if every hub has enough bandwidth for its load.

fun fits-capacities(n :: SensorNet) -> Boolean:
  doc: "Checks if every hub has enough bandwidth."
  cases (SensorNet) n:
    | sensor(rate) => true
    | hub(bw, l, r) =>
      (bw >= (total-load(l) + total-load(r))) and
      fits-capacities(l) and
      fits-capacities(r)
  end
where:
  fits-capacities(sA) is true
  fits-capacities(core) is false
  fits-capacities(hub(150, sensor(60), sensor(120))) is false
  fits-capacities(hub(225, sensor(180), sensor(45))) is true
end


#Task 3
# Finds the depth of the deepest sensor in the network.

fun deepest-depth(n :: SensorNet) -> Number:
  doc: "Finds the depth of the deepest sensor."
  cases (SensorNet) n:
    | sensor(rate) => 0
    | hub(bw, l, r) =>
      1 + num-max(deepest-depth(l), deepest-depth(r))
  end
where:
  deepest-depth(sA) is 0
  deepest-depth(hub1) is 1
  deepest-depth(core) is 2
end


#Task 4
# Divides each sensor rate by the scaling factor.

fun apply-scale(n :: SensorNet, s :: Number) -> SensorNet:
  doc: "Divides all sensor rates by the scaling factor."
  cases (SensorNet) n:
    | sensor(rate) => sensor(rate / s)
    | hub(bw, l, r) =>
      hub(bw, apply-scale(l, s), apply-scale(r, s))
  end
where:
  total-load(apply-scale(core, 1.2)) is 187.5
  total-load(apply-scale(core, 2)) is 112.5
  total-load(apply-scale(hub1, 2)) is 90
end


#Helper Function
# Finds the minimum scaling factor needed for the network.

fun needed-scale(n :: SensorNet) -> Number:
  doc: "Calculates the required scaling factor."
  cases (SensorNet) n:
    | sensor(rate) => 1
    | hub(bw, l, r) =>
      block:
        load = total-load(l) + total-load(r)
        here = load / bw
        num-max(num-max(here, needed-scale(l)), needed-scale(r))
      end
  end
where:
  needed-scale(core) is 1.2
  needed-scale(hub1) is 1.2
end


#Task 5 (Optional)
# Scales the network enough to make it feasible.

fun scale-to-fit(n :: SensorNet) -> SensorNet:
  doc: "Scales the network enough to make it feasible."
  s = needed-scale(n)
  if s <= 1:
    n
  else:
    apply-scale(n, s)
  end
where:
  fits-capacities(scale-to-fit(core)) is true
  total-load(scale-to-fit(core)) is 187.5
  total-load(scale-to-fit(core)) is
    total-load(core) / needed-scale(core)
end