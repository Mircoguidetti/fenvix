module f1(input logic clk, input logic [1:0] s, p, q, input logic en, flush, output logic [7:0] y, z);
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4], n [4];
 always_ff @(posedge clk) r <= n;
 always_comb begin
  if (flush) for (int i = 0; i < 4; i++) begin n[i].v = 0; n[i].d = 0; end
  else for (int i = 0; i < 4; i++) begin n[i].v = r[i].v; n[i].d = r[i].d; end
  if (en) n[p].v = !n[q].v; end
 assign y = r[s]; assign z = r[0];
endmodule
module f2(input logic clk, input logic [1:0] s, p, q, input logic en, flush, output logic [7:0] y, z);
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4], n [4];
 always_ff @(posedge clk) r <= n;
 always_comb begin
  for (int i = 0; i < 4; i++) begin if (flush) begin n[i].v = 0; n[i].d = 0; end
  else begin n[i].v = r[i].v; n[i].d = r[i].d; end end
  if (en) n[p].v = !n[q].v; end
 assign y = r[s]; assign z = r[0];
endmodule
module f3(input logic clk, input logic [1:0] s, p, q, input logic en, flush, output logic [7:0] y, z);
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4], n [4];
 always_ff @(posedge clk) r <= n;
 always_comb begin
  for (int i = 0; i < 4; i++) begin if (flush) n[i].v = 0; else n[i].v = r[i].v; n[i].d = r[i].d; end
  if (en) n[p].v = !n[q].v; end
 assign y = r[s]; assign z = r[0];
endmodule
module f4(input logic clk, input logic [1:0] s, p, q, input logic en, flush, output logic [7:0] y, z);
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4], n [4];
 always_ff @(posedge clk) r <= n;
 always_comb begin
  if (flush) for (int i = 0; i < 4; i++) begin n[i] = 0; end
  else for (int i = 0; i < 4; i++) begin n[i].v = r[i].v; n[i].d = r[i].d; end
  if (en) n[p].v = !n[q].v; end
 assign y = r[s]; assign z = r[0];
endmodule
module f5(input logic clk, input logic [1:0] s, p, q, input logic en, flush, output logic [7:0] y, z);
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4], n [4];
 always_ff @(posedge clk) r <= n;
 always_comb begin
  if (flush) for (int i = 0; i < 4; i++) begin n[i] = 0; end
  else for (int i = 0; i < 4; i++) begin n[i] = r[i]; end
  if (en) n[p].v = !n[q].v; end
 assign y = r[s]; assign z = r[0];
endmodule
module f6(input logic clk, input logic [1:0] s, p, q, input logic en, flush, output logic [7:0] y, z);
 typedef struct packed {logic v; logic [6:0] d;} e; e r [4], n [4];
 always_ff @(posedge clk) r <= n;
 always_comb begin
  if (flush) n = '{default: '0};
  else for (int i = 0; i < 4; i++) begin n[i].v = r[i].v; n[i].d = en ? r[i].d : 0; end
  if (en) n[p].v = !n[q].v; end
 assign y = r[s]; assign z = r[0];
endmodule
module f7(input logic clk, input logic [1:0] s, p, q, input logic en, flush, input logic [15:0] a, output logic [15:0] y);
 logic [15:0] w [4];
 always_comb begin
  if (flush) for (int i = 0; i < 4; i++) begin w[i][7:0] = a[7:0]; w[i][15:8] = a[7:0]; end
  else for (int i = 0; i < 4; i++) begin w[i][7:0] = a[15:8]; w[i][15:8] = i; end
  if (en) w[p] = w[q] >> 1; end
 assign y = w[s];
endmodule
