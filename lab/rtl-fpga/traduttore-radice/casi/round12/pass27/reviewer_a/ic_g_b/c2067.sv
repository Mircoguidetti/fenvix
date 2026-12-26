//C clk=2
module c2067(input clk, input signed [47:0] a0, input [31:0] a1, input signed [69:0] a2, input [30:0] a3, input [30:0] a4, input signed [14:0] a5, output logic [1:0] o0, output logic [2:0] o1, output logic [99:0] o2, output logic [63:0] o3, output logic [15:0] o4, output logic [127:0] o5, output logic [8:0] o6);
wire [7:0] w0 = a1 + a5;
wire [6:0] w1 = a4 - a3;
wire [30:0] w2 = a0 * a4;
always_comb if ({a0, w1}) o0 = a0; else o0 = (|(w2) + (w0 | a4));
assign o1 = (!a3 ? ((a5 != a2) && 48'(1'b1)) : (w1 >>> (40'd7 * 2)));
assign o2 = ((&(a1) <<< w1) >> 24);
always_ff @(posedge clk) o3 <= ((!(w2) * {a5, a4}) << w0);
always_comb if (((0 >> w0) >> w0)) o4 = (a4 <<< 4); else o4 = (9'(w1) + $unsigned(a4));
always_ff @(posedge clk) o5 <= (1 ** 2);
always_ff @(posedge clk) o6 <= (((w0 * w1) ? (8'sd5 >>> a5) : (w1 == 64'd2)) < {a3, a3});
endmodule
