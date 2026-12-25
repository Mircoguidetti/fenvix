//T d_strm2
module d_strm2(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] q[2]; always_comb begin q[0]=a; q[1]=b; end assign z={<<2{a,b}}; assign y={<<{a^b}};
endmodule
