//--- soon1
module t(input [3:0] a, b, input c, output logic [3:0] y, z);
 logic [3:0] n [4];
 always_comb begin n[0]=a; n[1]=b; if (c) n[0]=b; if (c) n[1]=a; n[0]=n[0]^1; y = n[3]; n[2]=a; n[3]=a+b; end
 assign z = n[3];
endmodule
//--- soon2
module t(input [3:0] a, b, input [1:0] i, input c, output logic [3:0] y, z);
 logic [3:0] n [4];
 always_comb begin n[0]=a; n[0]=n[0]^b; n[1]=b; n[1]=n[1]^a; y = n[i]; n[2]=a; n[3]=a+b; end
 assign z = n[3];
endmodule
//--- soon3
module t(input [3:0] a, b, input c, output logic [3:0] y, z);
 logic [3:0] n [2];
 always_comb begin y = n[1]; n[0]=a; n[1]=b; end
 assign z = n[0];
endmodule
//--- soon4
module t(input [3:0] a, b, input [1:0] i, input c, output logic [3:0] y, z);
 logic [3:0] n [2];
 always_comb begin n[0]=a; if (c) n[1]=b; y = n[1]; n[1]=a; end
 assign z = n[1];
endmodule
//--- soon5
module t(input [3:0] a, b, input c, output logic [3:0] y, z);
 logic [3:0] n;
 always_comb begin n[1:0]=a[1:0]; y = n; n=b; end
 assign z = n;
endmodule
//--- soon6
module t(input [3:0] a, b, input c, output logic [3:0] y, z);
 typedef struct {logic [3:0] u, v;} s; s n;
 always_comb begin n.u=a; y = n.v; n.v=b; end
 assign z = n.u;
endmodule
//--- latchpart
module t(input [3:0] a, b, input c, output logic [3:0] y);
 always_comb begin if (c) y[1:0] = a[1:0]; y[3:2] = b[1:0]; end
endmodule
//--- combnosig
module t(input clk, input [3:0] a, b, output logic [3:0] y); always @(a) y = a & b; endmodule
//--- initcomb
module t(input [3:0] a, output logic [3:0] y); logic [3:0] k = 4'd5; always @(a) y = a + k; endmodule
//--- timez
module t(input clk, input a, output logic y); always_ff @(posedge clk or posedge a) if (a) y <= 0; else y <= ~y; endmodule
//--- asyncload
module t(input clk, input ld, input [3:0] d, output logic [3:0] y); always_ff @(posedge clk or posedge ld) if (ld) y <= d; else y <= y + 1; endmodule
//--- asyncneg
module t(input clk, input rst_n, set_n, output logic y); always @(posedge clk or negedge rst_n or negedge set_n) if (!rst_n) y <= 0; else if (!set_n) y <= 1; else y <= ~y; endmodule
//--- bothedge
module t(input clk, input [3:0] d, output logic [3:0] y); always @(clk) y <= d; endmodule
//--- edgekw
module t(input clk, input [3:0] d, output logic [3:0] y); always @(edge clk) y <= d; endmodule
//--- negwide
module t(input clk, input [3:0] c, input d, output logic q); always @(posedge c) q <= d; endmodule
//--- nbainit
module t(input clk, input d, output logic q, r); initial begin q <= 1; r = q; end always @(posedge clk) q <= d; endmodule
//--- initorder
module t(input clk, input d, output logic q, r); logic a = 1; logic b = a; initial q = b; always @(posedge clk) begin q <= d; r <= b; end endmodule
//--- ffblock
module t(input clk, input [3:0] d, output logic [3:0] q, r); always @(posedge clk) q = d; always @(posedge clk) r = q; endmodule
//--- constfun
module t(input [7:0] a, output logic [7:0] y); function automatic int clog(input int v); clog = 0; while ((1<<clog) < v) clog++; endfunction localparam W = clog(8); assign y = a[W-1:0] + W; endmodule
//--- partport
module s(input [3:0] a, output [3:0] y); assign y = ~a; endmodule
module t(input [3:0] a, output [3:0] y); s u(.a({a[1:0], 1'b1}), .y(y[2:0])); assign y[3] = 0; endmodule
