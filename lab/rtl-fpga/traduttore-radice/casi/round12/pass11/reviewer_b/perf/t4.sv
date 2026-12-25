// top=t
module t(input clk, rst, v, input [127:0] h, d, output logic [127:0] y); function automatic [127:0] gm(input [127:0] x, h); logic [127:0] z, w; z=0; w=h; for (int i=0;i<128;i++) begin if (x[127-i]) z^=w; w = w[0] ? (w>>1)^{8'he1,120'b0} : w>>1; end return z; endfunction always_ff @(posedge clk) if (rst) y<=0; else if (v) y<=gm(y^d,h); endmodule
