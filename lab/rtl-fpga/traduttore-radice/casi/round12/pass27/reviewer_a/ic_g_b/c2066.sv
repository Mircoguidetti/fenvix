//C clk=2
module c2066(input clk, input [7:0] a0, input signed [62:0] a1, input signed [6:0] a2, input [47:0] a3, input [1:0] a4, input signed [62:0] a5, output logic signed [64:0] o0, output logic [4:0] o1, output logic [64:0] o2, output logic signed [39:0] o3, output logic [6:0] o4, output logic [127:0] o5, output logic [6:0] o6);
wire signed [95:0] w0 = a2 ^ a3;
wire [62:0] w1 = w0 ^ a2;
wire signed [64:0] w2 = a3 * a2;
always_comb case ($countones(w1)) 8'sd5: o0 = ((3 - 33'h1ffffffff) - (-1 + 32'hffffffff)); a3: o0 = (a3 >> a0); default: o0 = ((0 + a3) & (w2 | w2)); endcase
always_ff @(posedge clk) o1 <= (((2 ** a4) >> 26) - a3);
always_ff @(posedge clk) o2 <= (((w2 ** $unsigned(a4)) - $signed(a5)) & ~((&w0 ? 1'b1 : a0)));
always_comb case ($unsigned(w0)) 8'sd5: o3 = ((32'hffffffff == a2) > (a0 | 1'b1)); a3: o3 = {2{a4}}; default: o3 = $unsigned((w0 ^ a1)); endcase
always_comb case ((-1 ** 2)) 2: o4 = 1'($countones(a4)); a5: o4 = (&w1 ? 32'hffffffff : 3); default: o4 = ((64'd2 - a2) ? (40'd7 - a5) : (a2 + 64'd2)); endcase
always_ff @(posedge clk) o5 <= ((^w0 ? (1'b1 | a1) : (a3 ^ w2)) + (2'(1'b1) << a2));
always_ff @(posedge clk) o6 <= !((8'sd5 ** a4));
endmodule
