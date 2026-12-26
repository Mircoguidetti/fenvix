module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y=f(a); function automatic logic [7:0] f(logic [7:0] x); f=x+N; endfunction localparam N=5; assign r=8'(a+5);

endmodule
