//# mux
module t(input clk, input signed [15:0] a, input s, output logic [15:0] o); 
function automatic logic [15:0] pick(input logic signed [15:0] v, input k); return k ? 16'(v >>> 2) : 16'h1234; endfunction 
localparam [15:0] R = pick(16'sd64, 1'b1); always_ff @(posedge clk) if (a == 0) o <= R; else o <= pick(a, s); endmodule
