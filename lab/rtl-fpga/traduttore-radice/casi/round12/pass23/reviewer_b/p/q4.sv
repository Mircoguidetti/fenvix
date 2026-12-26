module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [2:0][7:0] pipe; always_ff @(posedge clk) pipe<={pipe[1:0],a}; assign y=pipe[2]; logic [7:0] p1,p2,p3; always_ff @(posedge clk) begin p1<=a;p2<=p1;p3<=p2; end assign r=p3;

endmodule
