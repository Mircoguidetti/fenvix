//# signed_all
module t(input clk, input signed [15:0] a, output logic signed [15:0] o); 
function automatic logic signed [15:0] rnd(input logic signed [15:0] v); return 16'(v >>> 4) + 16'sd1; endfunction 
localparam logic signed [15:0] INIT = rnd(16'sd160); always_ff @(posedge clk) o <= rnd(a) + INIT; endmodule
