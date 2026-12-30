module s2a(input logic [7:0] r, input logic c, output logic [7:0] y); int w; always_comb begin w=-1; for (int i=0;i<8;i++) if (r[i]) w=i; y=0; if (w != -2) y[w]=1; end endmodule
module s2b(input logic [7:0] r, input logic c, output logic [7:0] y); int w; always_comb begin w=-1; for (int i=0;i<8;i++) if (r[i]) w=i; y=0; if (w >= 0 || c) y[w]=1; end endmodule
module s2c(input logic [7:0] r, input logic c, output logic [6:0] y); int w; always_comb begin w=-1; for (int i=0;i<8;i++) if (r[i]) w=i; y=0; if (w >= 0) y[w]=1; end endmodule
module s2d(input logic [7:0] r, input logic c, output logic [7:0] y); logic signed [4:0] w; always_comb begin w=-1; for (int i=0;i<8;i++) if (r[i]) w=5'(i); y=0; if (w > -1) y[w]=1; if (c) y[w+1]=0; end endmodule
module s2e(input logic [7:0] r, input logic c, output logic [7:0] y); int w; always_comb begin w=c?-9:-1; for (int i=0;i<8;i++) if (r[i]) w=i; y=0; if (w != -1) y[w]=1; end endmodule
module s2f(input logic [7:0] r, input logic c, output logic [7:0] y); int w; always_comb begin w=-1; for (int i=0;i<8;i++) if (r[i]) w=i; y=0; if (w >= 0) y[w]=1; end endmodule
module s2g(input logic [7:0] r, input logic c, output logic [3:0] y); int w; always_comb begin w=-1; for (int i=0;i<8;i++) if (r[i]) w=i; y=0; if (w >= 0) y[w]=1; end endmodule
module s2h(input logic [7:0] r, input logic c, output logic [7:0] y); int w; always_comb begin w=-1; for (int i=0;i<8;i++) if (r[i]) w=i; y=0; if (w >= 0) y[w+1]=1; if (w!=-1) y[7-w]^=1; end endmodule
module s2i(input logic [7:0] r, input logic c, output logic [7:0] y); int w; always_comb begin w=-1; for (int i=0;i<8;i++) if (r[i]) w=i; y=0; if (w[31]) y=0; else y[w]=1; end endmodule
module s2j(input logic [7:0] r, input logic c, output logic [7:0] y); int w; always_comb begin w=-1; for (int i=0;i<8;i++) if (r[i]) w=i; y=0; if (c || !w[31]) y[w]=1; end endmodule
