//C clk=2
module c2061(input clk, input [32:0] a0, input [95:0] a1, input [63:0] a2, input signed [63:0] a3, input signed [14:0] a4, input [39:0] a5, output logic [63:0] o0, output logic [127:0] o1, output logic [95:0] o2, output logic [15:0] o3, output logic [63:0] o4, output logic [1:0] o5, output logic signed [2:0] o6);
wire signed [99:0] w0 = a0 * a0;
wire [15:0] w1 = a2 ^ a5;
wire [30:0] w2 = a4 + a0;
always_comb if ($unsigned($signed(a3))) o0 = ((w2 & a5) >> a2); else o0 = ({a1, a1} ^ (a0 << 40));
assign o1 = (((a5 + a3) | (^a2 ? a3 : w0)) & ((a2 & w0) >> 24));
always_comb if ((a2 >> 35)) o2 = ((a1 & w2) ? {3{a4}} : (1 >= a1)); else o2 = ((w1 + 0) * 100'(a0));
always_comb case (128'(w1)) 32'hffffffff: o3 = ((a1 | 1'b1) | a2); w2: o3 = a4[10:3]; default: o3 = (2 ** 2); endcase
always_ff @(posedge clk) o4 <= (((w2 >> a0) * (a2 - a0)) <<< a3[57:40]);
always_comb if (((w1 >= 33'h1ffffffff) * (a4 * a2))) o5 = {w2, a4}; else o5 = ((w2 ^ a1) ^ (w0 ^ a0));
always_ff @(posedge clk) o6 <= (((&w2 ? 3 : a2) ^ (a3 & a1)) <<< 15);
endmodule
