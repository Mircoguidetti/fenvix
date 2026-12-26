//C clk=2,cc=4@1,dd=6@2
module n3(input clk, input cc, input dd, input [7:0] a, output logic [7:0] o, output logic q);
 wire m = a[7] ? cc : dd; logic s; always_ff @(negedge m) s <= a[0]; always_ff @(posedge clk) o <= {7'd0, s} + o; assign q = m;
endmodule
