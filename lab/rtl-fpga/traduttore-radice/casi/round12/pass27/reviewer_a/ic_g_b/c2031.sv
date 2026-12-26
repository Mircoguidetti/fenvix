//C clk=2
module c2031(input clk, input signed [32:0] a0, input signed [47:0] a1, input signed [4:0] a2, input signed [99:0] a3, input [15:0] a4, input signed [64:0] a5, output logic [2:0] o0, output logic signed [4:0] o1, output logic signed [7:0] o2, output logic signed [39:0] o3, output logic [127:0] o4, output logic signed [95:0] o5, output logic [30:0] o6);
wire signed [127:0] w0 = a4 * a0;
wire [62:0] w1 = a4 + a3;
wire [99:0] w2 = a1 + w0;
assign o0 = $countones(a5);
always_comb if ((1'b1 ** 2)) o1 = ((w2 << 22) | (w1 >> a2)); else o1 = (2 ** a4);
always_ff @(posedge clk) o2 <= (a5 ** 2);
always_ff @(posedge clk) o3 <= {a3, a3};
always_comb case ((64'd2 | a4)) 8'sd5: o4 = ({1{a5}} || (w0 << a2)); a5: o4 = (a0 && a1); default: o4 = ((^a2 ? 64'h8000000000000000 : a3) | (a0 + a1)); endcase
always_comb if ({4{a3}}) o5 = 17'((64'd2 * w0)); else o5 = a4[11:11];
always_comb case ((64'd2 < 2)) -8'sd3: o6 = ((a1 + a3) >>> a2); w1: o6 = (1'b1 > a2); default: o6 = $signed((w0 * w2)); endcase
endmodule
