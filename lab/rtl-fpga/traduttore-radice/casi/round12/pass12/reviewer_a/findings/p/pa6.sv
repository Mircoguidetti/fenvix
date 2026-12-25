module pa6(input clk, input [63:0] a, b, output logic [127:0] p, output logic [63:0] q, r);
 always_comb begin logic [127:0] acc; acc = 0; for (int i=0;i<64;i++) if (b[i]) acc = acc + ({64'd0,a} << i); p = acc; end
 always_comb begin logic [64:0] rem; rem = 0; q = 0; for (int i=63;i>=0;i--) begin rem = {rem[63:0], a[i]}; if (rem >= {1'b0,b}) begin rem = rem - b; q[i] = 1; end end r = rem[63:0]; end
endmodule
