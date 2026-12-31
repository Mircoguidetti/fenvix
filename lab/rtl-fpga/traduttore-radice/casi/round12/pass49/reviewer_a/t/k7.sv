//TOP t
module t(input clk, rst, input [1023:0] d, output logic [31:0] c); function automatic [31:0] f(input [31:0] c, input [1023:0] d); for (int i=0;i<1024;i++) c = {c[30:0],1'b0} ^ ((c[31]^d[i]) ? 32'h04C11DB7 : 0); return c; endfunction always_ff @(posedge clk) if (rst) c <= '1; else c <= f(c,d); endmodule
