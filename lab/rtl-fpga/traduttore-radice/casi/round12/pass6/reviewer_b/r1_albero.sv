module r1_albero(input clk, input [7:0] b, output logic [7:0] y, z);
 // tree function over a ROM
 logic [7:0] rom [8]; initial for (int i=0;i<8;i++) rom[i] = 8'(i*37+5);
 function automatic logic [7:0] sum(input logic [3:0] lo, input logic [3:0] n); if (n == 1) sum = rom[lo[2:0]]; else sum = sum(lo, n>>1) + sum(lo + (n>>1), n>>1); endfunction
 always_ff @(posedge clk) y <= b ^ z; assign z = sum(0, 8);
endmodule
