//C clk=2
module c2025(input clk, input signed [7:0] a0, input [127:0] a1, input [99:0] a2, input [4:0] a3, input [8:0] a4, input signed [16:0] a5, output logic [2:0] o0, output logic [15:0] o1, output logic signed [6:0] o2, output logic [2:0] o3, output logic signed [39:0] o4, output logic signed [64:0] o5, output logic signed [7:0] o6);
wire [1:0] w0 = a4 ^ a4;
wire [30:0] w1 = a2 - a0;
wire [47:0] w2 = a1 + w0;
always_ff @(posedge clk) o0 <= (((w0 | w2) & (2 ** 2)) == ({4{a4}} + (&a2 ? 2 : a2)));
always_comb case ({w1, a4}) 33'h1ffffffff: o1 = ((64'd2 + w2) & a0[7:0]); a2: o1 = (a2 || a5); default: o1 = ((a0 - w1) << (a0 <<< a0)); endcase
always_ff @(posedge clk) o2 <= (((&w2 ? a0 : w2) <= w2) - {3{a1}});
assign o3 = (a5[7:6] > (&a3 ? (!a5 ? a3 : w1) : (a1 ^ a5)));
assign o4 = (((64'h8000000000000000 + w2) != (a2 * 33'h1ffffffff)) && ((2 ** $unsigned(a3)) | (a1 | a4)));
always_comb case ((64'd2 & a2)) 64'd2: o5 = 64'((w2 + a1)); a2: o5 = a4[8:5]; default: o5 = a4; endcase
always_ff @(posedge clk) o6 <= (((w2 >> a4) - 48'(w1)) | 128'((w0 - a1)));
endmodule
