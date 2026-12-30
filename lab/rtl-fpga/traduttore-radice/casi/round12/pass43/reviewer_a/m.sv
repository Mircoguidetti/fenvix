//@@
module mA(input clk, input [1:0] we, input [1:0][3:0] be, input [1:0][2:0] wa, input [1:0][31:0] wd, input [2:0] ra, output [31:0] rd, output logic [3:0] par);
 logic [31:0] m [8]; logic [3:0] cnt;
 for (genvar p=0;p<2;p++) begin: g
  always_ff @(posedge clk) if (we[p]) begin for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8]; cnt[p*2+:2] <= cnt[p*2+:2] + 1; end
 end
 assign rd = m[ra]; assign par = cnt;
endmodule
//@@
module mB(input clk, input [1:0] we, input [2:0] wa0, wa1, input [31:0] wd0, wd1, input [2:0] ra, output [31:0] rd);
 logic [31:0] m [8]; wire [1:0][2:0] wa = {wa1, wa0}; wire [1:0][31:0] wd = {wd1, wd0};
 for (genvar p=0;p<2;p++) begin: g
  always_ff @(posedge clk) if (we[1-p]) m[wa[1-p]] <= wd[1-p];
 end
 assign rd = m[ra];
endmodule
//@@
module mC(input clk, rst, input [2:0] we, input [2:0][2:0] wa, input [2:0][15:0] wd, input [2:0] ra, output [15:0] rd, output logic [2:0] last);
 logic [7:0][15:0] m; logic [2:0] l;
 for (genvar p=0;p<3;p++) begin: g
  logic [15:0] h; always_ff @(posedge clk) h <= wd[p];
  always_ff @(posedge clk) begin if (we[p]) m[wa[p]] <= h; if (we[p]) l <= 3'(p); end
 end
 always_ff @(posedge clk) if (rst) m[0] <= 0;
 assign rd = m[ra]; assign last = l;
endmodule
//@@
module mD(input clk, input [2:0] we, input [2:0][2:0] wa, input [15:0] d, input [2:0] ra, output [15:0] rd, output [3:0] c);
 logic [15:0] m [8]; logic [3:0] n;  // the copies differ only by an if and by a shared signal
 for (genvar p=0;p<3;p++) begin: g
  if (p != 1) begin: a always_ff @(posedge clk) if (we[p] | we[1]) m[wa[p]] <= d; end
  else begin: b always_ff @(posedge clk) begin if (we[1] & we[0]) m[wa[2]] <= ~d; if (we[1]) n <= n + 1; end end
 end
 assign rd = m[ra]; assign c = n;
endmodule
//@@
module mE(input clk, input [3:0] we, input [3:0][1:0] wa, input [3:0][7:0] wd, input [1:0] ra, output [7:0] rd);
 logic [7:0] m [4]; // two generate levels, reads of other ports
 for (genvar i=0;i<2;i++) for (genvar j=0;j<2;j++) begin: g
  localparam int P = 3-(i*2+j);
  always_ff @(posedge clk) if (we[P] && !(we[(P+1)%4] && wa[P]==wa[(P+1)%4])) m[wa[P]] <= wd[P] ^ wd[(P+1)%4];
 end
 assign rd = m[ra];
endmodule
//@@

module mF(input clk, input [1:0] en, we, input [2:0] a0, a1, input [7:0] d0, d1, input [2:0] ra, output [7:0] rd);
 logic [7:0] m [8]; wire [2:0] a [2] = '{a0, a1}; wire [7:0] d [2] = '{d0,d1};
 for (genvar p=0;p<2;p++) begin: g always_ff @(posedge clk) begin automatic logic [7:0] t = d[p]; if (en[p]) t = t + 1; if (we[p]) m[a[p]] <= t; end end
 assign rd = m[ra];
endmodule
//@@
module mG(input clk, input [2:0] we, input [2:0][2:0] wa, input [2:0][7:0] wd, input [2:0] ra, output [7:0] rd, output [2:0] v);
 logic [7:0] m [8]; logic [7:0] vld; 
 for (genvar p=0;p<3;p++) begin: g
  always_ff @(posedge clk) begin if (we[p]) begin m[wa[p]] <= wd[p]; vld[wa[p]] <= 1; end end
 end
 always_ff @(posedge clk) if (we == 0) vld[ra] <= 0;
 assign rd = m[ra]; assign v = {vld[ra], vld[1:0]};
endmodule
