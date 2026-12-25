// cordic step / float add pieces with wide shifts and sticky
module u03(input clk, input [31:0] a, b, output reg [31:0] s);
 reg [7:0] ea, eb, d; reg [26:0] ma, mb; reg st; reg [27:0] r; reg sg; reg [4:0] lz; integer i; reg [7:0] e;
 always @* begin if (a[30:0] >= b[30:0]) begin ea=a[30:23]; eb=b[30:23]; ma={|a[30:23],a[22:0],3'b0}; mb={|b[30:23],b[22:0],3'b0}; sg=a[31]; end else begin ea=b[30:23]; eb=a[30:23]; ma={|b[30:23],b[22:0],3'b0}; mb={|a[30:23],a[22:0],3'b0}; sg=b[31]; end
  d = ea - eb; st = 0; if (d > 26) begin st = |mb; mb = 0; end else begin for (i=0;i<27;i=i+1) if (i < d) st = st | mb[i]; mb = mb >> d; end mb[0] = mb[0] | st; r = (a[31]^b[31]) ? ma - mb : ma + mb; lz = 27;
  for (i=0;i<27;i=i+1) if (r[i]) lz = 26 - i; e = ea; if (r[27]) begin r = {1'b0, r[27:2], r[1]|r[0]}; e = e + 1; end else if (e > lz) begin r = r << lz; e = e - lz; end else begin r = e == 0 ? r : r << (e-1); e = 0; end end
 always @(posedge clk) s <= {sg, e, r[25:3]} + (r[2] & (r[1] | r[0] | r[3])); endmodule