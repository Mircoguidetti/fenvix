//# f5
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic signed [15:0] f(input signed [15:0] n); f = n; for (integer i = -3; i < 3; i = i + 1) begin f = f + i * n; f = f >>> 1; if (f < 0) f = -f - 5; else f = f - 100; f = f % 1000; end endfunction
localparam signed [31:0] P = f(-16'sd1234); assign o = P ^ d; endmodule
