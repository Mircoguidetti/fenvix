//C clk=2
module c2015(input clk, input signed [7:0] a0, input [63:0] a1, input signed [1:0] a2, input signed [16:0] a3, input [95:0] a4, input [30:0] a5, output logic [69:0] o0, output logic signed [62:0] o1, output logic [16:0] o2, output logic [31:0] o3, output logic [64:0] o4, output logic [31:0] o5, output logic [30:0] o6);
wire [127:0] w0 = a4 - a2;
wire signed [6:0] w1 = a1 ^ a1;
wire [4:0] w2 = a1 ^ a4;
assign o0 = (((a3 ^ w1) + {3{a1}}) & a2);
always_ff @(posedge clk) o1 <= ((a5 | (w1 | -8'sd3)) <<< a1);
always_comb if (((&a0 ? a2 : 32'hffffffff) + (a1 >>> a0))) o2 = ({w0, a0} + (40'd7 * a0)); else o2 = {4{a1}};
always_comb case (&(a4)) -8'sd3: o3 = (2 ** 3); a1: o3 = (w1 ^ a0); default: o3 = ((!w2 ? w0 : w1) << a1); endcase
always_comb if ((&a2 ? (w1 <= a0) : a1)) o4 = (2 ** a2); else o4 = ((32'hffffffff & 32'hffffffff) & (2 ** $unsigned(w2)));
assign o5 = (2 ** w2);
assign o6 = (a1 != ({1{w0}} << 15));
endmodule
