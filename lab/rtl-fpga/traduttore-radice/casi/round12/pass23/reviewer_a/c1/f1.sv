//# f1
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input [7:0] p); logic [31:0] c; c = 0; for (int i=0;i<8;i++) c = c[31]^p[i] ? {c[30:0],1'b1} ^ 32'h04c11db7 : c << 1; for (int k=7;k>=0;k--) begin if (k==3) continue; if (k == 1) break; c[k*4 +: 4] = c[k*4 +: 4] + p[3:0]; end return c; endfunction
localparam [31:0] P = f(8'ha5); assign o = P ^ (d == 8'ha5 ? f(d) : 0); endmodule
