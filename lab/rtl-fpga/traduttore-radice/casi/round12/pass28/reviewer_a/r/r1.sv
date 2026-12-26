//C clk=2
module r1(input clk, input [7:0] a, output logic [7:0] o, p);
 always_ff @(posedge clk) {<<3{o}} <= a; assign p = {<<3{a}};
endmodule
