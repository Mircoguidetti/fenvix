
module case_inside (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_comb case (d) inside [16'd0:16'd15]: y = 1; 16'h1???, 16'h2???: y = 2; [16'h4000:16'h5fff]: y = e; default: y = 0; endcase
endmodule
