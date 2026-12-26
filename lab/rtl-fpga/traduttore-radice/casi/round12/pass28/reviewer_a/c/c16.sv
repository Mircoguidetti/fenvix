//C clk=2
module c16(input clk, input signed [3:0] s, input signed [3:0] e, output logic [63:0] o, output logic [15:0] p, output logic [7:0] q, r);
 assign o = 64'(s ** e); assign p = s ** e; assign q = (s ** e) + 8'd1; assign r = {4'd0, s ** e};
endmodule
