module d1(input logic clk, input logic [7:0] a,b, output logic [7:0] y, output logic [7:0] z);
 logic [7:0] q0,q1; always_ff @(posedge clk) begin q0<=a; q1<=b; end assign y = clk ? q0 : q1; assign z=q0^q1;
endmodule
