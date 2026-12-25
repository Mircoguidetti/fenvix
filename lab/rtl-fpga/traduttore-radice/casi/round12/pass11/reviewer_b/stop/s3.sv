// top=t
module t(input clk, input [7:0] a, b, input [1:0] op, output logic [7:0] y);
 wire [8:0] c; assign c[0]=op[0];
 for (genvar i=0;i<8;i++) assign c[i+1] = (a[i]&b[i]) | (c[i]&(a[i]^b[i]));
 always_comb begin y = a; case (op) 2'd1: begin logic [7:0] s; s = a^b^c[7:0]; y = c[8] ? ~s : s; end default: ; endcase end
endmodule
