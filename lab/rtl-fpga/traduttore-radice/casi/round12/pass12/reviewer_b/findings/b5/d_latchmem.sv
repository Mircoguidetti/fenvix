//T d_latchmem
module d_latchmem(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] m[4]; always_latch if (s) m[i[1:0]]=a; assign y=m[b[1:0]]; assign z=0;
endmodule
