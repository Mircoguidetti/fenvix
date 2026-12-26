//C clk=2
module gp37(input clk, input signed [99:0] e, input [2:0] a, input signed [2:0] s, input signed [2:0] w, output logic signed [31:0] o0, output logic signed [31:0] o1, output logic [31:0] o2, output logic signed [69:0] o3, output logic [32:0] o4, output logic signed [0:0] o5);
always_ff @(posedge clk) o0 <= (s ** e) < s;
always_ff @(posedge clk) o1 <= (s ** e) % 5;
assign o2 = -(s ** e);
always_ff @(posedge clk) o3 <= {2{16'((s ** e))}};
assign o4 = $countones((s ** e));
always_ff @(posedge clk) o5 <= (s ** e) >>> 1;
endmodule
