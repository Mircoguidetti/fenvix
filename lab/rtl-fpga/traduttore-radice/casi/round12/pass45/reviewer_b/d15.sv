module d15(input clk, input [7:0] a, b, input c, output logic [15:0] y); // wires with implicit truncation & signed shift combos
 wire signed [7:0] s = a; wire signed [15:0] m = s * $signed(b); wire [15:0] n = c ? m : {a, b}; wire signed [3:0] t = m >>> 4; always_ff @(posedge clk) y <= (c ? s : t) + (m > -16'sd5 ? n : '1) - {2{s[3:0] <<< 1}}; endmodule
