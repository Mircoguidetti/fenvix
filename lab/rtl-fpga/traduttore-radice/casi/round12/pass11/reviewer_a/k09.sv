module k09(input clk, input [255:0] a, input [7:0] s, input [1:0] op, output logic [255:0] y, output logic [8:0] pc, output logic [8:0] lz);
 always_comb begin lz = 256; for (int i=0;i<256;i++) if (a[i]) lz = 9'(255-i); pc = 0; for (int i=0;i<256;i++) pc += a[i]; end
 always_ff @(posedge clk) case (op) 0: y <= a << s; 1: y <= a >> s; 2: y <= $signed(a) >>> s; default: y <= (a << s) | (a >> (9'd256 - s)); endcase
endmodule
