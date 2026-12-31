
module sat_fn (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic logic signed [7:0] sat(input logic signed [15:0] x); return x > 127 ? 127 : x < -128 ? -128 : x; endfunction assign y = {sat(d), sat(-$signed(e))};
endmodule
