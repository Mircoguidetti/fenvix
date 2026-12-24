// @ outarrc - clk=2
module outarrc(input [7:0] d, output logic [7:0] o [0:3]);
assign o[0] = d; assign o[1] = ~d; assign o[2] = d+1; assign o[3] = d-1;
endmodule
