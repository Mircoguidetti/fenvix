//C clk=2
module gp25(input clk, input [64:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic [69:0] o0, output logic signed [0:0] o1, output logic signed [69:0] o2, output logic [69:0] o3, output logic signed [14:0] o4, output logic signed [0:0] o5);
always_ff @(posedge clk) o0 <= {2{16'((3 ** e))}};
always_ff @(posedge clk) o1 <= {2{16'((3 ** e))}};
always_ff @(posedge clk) o2 <= (3 ** e) + a;
always_ff @(posedge clk) o3 <= (3 ** e) < s;
assign o4 = $countones((3 ** e));
assign o5 = ~(3 ** e);
endmodule
