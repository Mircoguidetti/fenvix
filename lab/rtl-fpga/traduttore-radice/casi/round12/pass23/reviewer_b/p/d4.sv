module dec #(parameter logic [7:0] ADDR=8'h42)(input [7:0] a, output [7:0] o); function automatic int waits(input logic [7:0] ad); case (ad) inside 8'b0100_????: waits=5; 8'b1???_????: waits=2; default: waits=0; endcase endfunction localparam int N=waits(ADDR); assign o=a+N; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
dec u(a,y[7:0]); dec #(8'h90) v(a,y[15:8]); assign y[63:16]=0; assign r={8'(a+2),8'(a+5)};

endmodule
