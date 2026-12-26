//C clk=2
module m1(input clk, input [7:0] a, output logic [7:0] y, z, w);
 logic [1:0] v; always_ff @(posedge clk) v <= a; 
 assign y = (v[3:2] == a[0]) ? 1 : 2; assign z = (v[2] == a[1]) + 3; assign w = {v[2:1]} == {1'b0, a[2]};
endmodule
