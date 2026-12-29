module t(input logic [15:0] a, b, input logic [3:0] op, output logic [15:0] y, output logic c, v, z, output logic [3:0] pe, output logic [31:0] onehot);
 logic [16:0] r; always_comb begin r = '0; v = 0; unique casez (op) 4'b000?: begin r = {1'b0,a} + {1'b0,op[0] ? ~b : b} + op[0]; v = (a[15] ^ b[15] ^ ~op[0]) & (a[15] ^ r[15]); end 4'b001?: r = op[0] ? a & b : a | b; 4'b0100: r = {a[0], 1'b0, a[15:1]}; 4'b0101: r = {{2{a[15]}}, a[15:1]}; 4'b0110: r = $signed(a) < $signed(b); 4'b0111: r = 17'(a[7:0] * b[7:0]); 4'b1???: r = {a,a} >> b[3:0]; endcase y = r[15:0]; c = r[16]; z = ~|r[15:0]; end
 always_comb begin pe = 'x; for (int i=15;i>=0;i--) if (a[i]) pe = i; onehot = 32'b1 << b[4:0]; end
endmodule
