//# round
module t(input clk, input signed [15:0] a, output logic [15:0] o); 
function automatic logic [15:0] rnd(input logic signed [15:0] v, input logic [15:0] off); logic [15:0] r; r = off + 16'(v >>> 4); return r; endfunction 
localparam logic [15:0] INIT = rnd(16'sd160, 16'd5); always_ff @(posedge clk) o <= rnd(a, INIT); endmodule
