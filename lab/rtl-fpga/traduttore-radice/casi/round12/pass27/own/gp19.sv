//C clk=2
module gp19(input clk, input signed [32:0] e, input [30:0] a, input signed [30:0] s, input signed [2:0] w, output logic signed [14:0] o0, output logic signed [0:0] o1, output logic [69:0] o2, output logic [0:0] o3, output logic [69:0] o4, output logic signed [69:0] o5);
always_ff @(posedge clk) o0 <= (2 ** e) < s;
assign o1 = -(2 ** e);
assign o2 = |(2 ** e);
always_ff @(posedge clk) o3 <= {2{16'((2 ** e))}};
assign o4 = (2 ** e) % 5;
always_ff @(posedge clk) o5 <= (2 ** e) >>> 1;
endmodule
