//C clk=2
module c2076(input clk, input [99:0] a0, input [47:0] a1, input signed [15:0] a2, input signed [31:0] a3, input signed [14:0] a4, input [64:0] a5, output logic signed [15:0] o0, output logic [6:0] o1, output logic [2:0] o2, output logic [16:0] o3, output logic signed [95:0] o4, output logic [31:0] o5, output logic [16:0] o6);
wire [64:0] w0 = a3 + a0;
wire [1:0] w1 = a4 >> a5;
wire [1:0] w2 = a4 - w0;
assign o0 = a2;
always_ff @(posedge clk) o1 <= ({a4, a2} + &(a4));
always_ff @(posedge clk) o2 <= {a2, w0};
assign o3 = (a0 & ((40'd7 ** $unsigned(w2)) - (a1 > w2)));
always_comb if (((0 >>> 55) <= (a1 | a2))) o4 = $countones(w0); else o4 = ((-8'sd3 << w1) != (w2 <<< w2));
always_ff @(posedge clk) o5 <= {a5, a2};
always_comb if (((a0 || a5) | w2)) o6 = -(70'(a2)); else o6 = w0;
endmodule
