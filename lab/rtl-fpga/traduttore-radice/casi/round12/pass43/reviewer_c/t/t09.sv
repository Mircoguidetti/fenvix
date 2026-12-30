module t09(input clk, input [31:0] a, output logic [31:0] y, z); // nested generate function w/ genvar param + macro functions
`define MAX(a,b) ((a) > (b) ? (a) : (b))
`define ROL(x,n) (((x) << (n)) | ((x) >> (32-(n))))
 function automatic [31:0] sig(input [31:0] x); sig = `ROL(x,7) ^ `ROL(x,18) ^ (x >> 3); endfunction always_ff @(posedge clk) begin y <= sig(a) + `MAX(a[15:0], a[31:16]); z <= `ROL(a, a[4:0]); end endmodule
