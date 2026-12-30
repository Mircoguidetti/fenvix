module k22(input clk, input [5:0] a, output logic signed [15:0] s, c); // sine table by integer function
function automatic logic signed [15:0] sn(input int k); int x, r; x = (k * 804) >> 4; r = x - ((((x * x) >>> 14) * x) >>> 14) / 6; return 16'(r); endfunction
logic signed [15:0] T [64]; for (genvar i = 0; i < 64; i++) assign T[i] = sn(i); always_ff @(posedge clk) begin s <= T[a]; c <= T[6'd63 - a]; end endmodule
