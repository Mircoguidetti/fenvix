//C clk=2
module c2074(input clk, input [0:0] a0, input [127:0] a1, input [2:0] a2, input [99:0] a3, input signed [14:0] a4, input [127:0] a5, output logic [16:0] o0, output logic [32:0] o1, output logic [95:0] o2, output logic [0:0] o3, output logic [1:0] o4, output logic signed [63:0] o5, output logic [32:0] o6);
wire [0:0] w0 = a2 + a5;
wire signed [1:0] w1 = a5 + a2;
wire signed [31:0] w2 = w0 ^ a3;
always_ff @(posedge clk) o0 <= (2 ** a2);
always_comb if (((|w2 ? a1 : a5) == (a1 <= w2))) o1 = ((&a1 ? a2 : a1) >>> (w2 >>> a2)); else o1 = ((a4 - a4) & (a2 * -8'sd3));
assign o2 = {w2, w0};
always_comb if ((^a5 ? $unsigned(a5) : w1)) o3 = (33'(a2) ^ (a5 >> a0)); else o3 = w2[29:22];
always_ff @(posedge clk) o4 <= ((~(1) << a2) & ((w0 | a4) ^ (a1 << 1)));
always_comb case ({4{w1}}) -8'sd3: o5 = ((w2 >> a2) + (40'd7 ** w2)); a4: o5 = (a4 - a1); default: o5 = ($signed(w0) << 40); endcase
always_ff @(posedge clk) o6 <= 31'(((2 ** a0) >>> w2));
endmodule
