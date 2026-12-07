% Test additive and multiplicative quantile corrections
function tests = testquantilebiases

% Collect the local quantile bias tests
tests = functiontests(localfunctions);
end

% Test multiplicative corrections at zero grid quantiles
function testZeroDenominatorsUseNeutralFactor(testCase)

% Compare finite and missing quantiles at zero denominators
station = [0 2 NaN 0 6];
raw = [0 0 NaN 2 3];
actual = getquantilebiases(station,raw,'multiplicative');
verifyEqual(testCase,actual,[1 1 NaN 0 2]);
end

% Test additive corrections
function testAdditiveBiasesAreUnchanged(testCase)

% Compare the corrections with the expected quantile differences
actual = getquantilebiases([0 2 NaN],[0 1 NaN],'additive');
verifyEqual(testCase,actual,[0 1 NaN]);
end

% Test rejection of an unknown correction type
function testUnknownBiasCorrectionTypeIsRejected(testCase)

% Check that the invalid option raises the expected error
verifyError(testCase,@() getquantilebiases(1,1,'unknown'),...
    'EQTM:getquantilebiases:InvalidBcType');
end
