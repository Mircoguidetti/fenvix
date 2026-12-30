// multi-port memories with byte enables, one process per port
module p1 #(parameter P=2)(input clk, input [P-1:0] we, input [P-1:0][3:0] be, input [P-1:0][2:0] wa, input [P-1:0][31:0] wd, input [2:0] ra, output logic [31:0] rd);
 logic [31:0] m [8];
 for (genvar p=0;p<P;p++) begin: g
  always_ff @(posedge clk) if (we[p]) for (int b=0;b<4;b++) if (be[p][b]) m[wa[p]][8*b+:8] <= wd[p][8*b+:8];
 end
 always_ff @(posedge clk) rd <= m[ra];
endmodule
module p2 #(parameter P=3)(input clk, input [P-1:0] we, input [P-1:0][2:0] wa, input [P-1:0][7:0] wd, input [2:0] ra, output [7:0] rd);
 logic [7:0] m [8];
 for (genvar p=P-1;p>=0;p--) begin: g
  always_ff @(posedge clk) if (we[p]) m[wa[p]] <= wd[p] + 8'(p);
 end
 assign rd = m[ra];
endmodule
module p3(input clk, input [2:0] we, input [2:0][2:0] wa, input [2:0][7:0] wd, input [2:0] ra, output [7:0] rd, output [7:0] z);
 logic [7:0][7:0] m; logic [7:0] q;
 for (genvar p=0;p<3;p++) begin: g
  wire e = we[p] & ~we[(p+1)%3];
  always_ff @(posedge clk) if (e) m[wa[p]] <= wd[p];
  always_ff @(posedge clk) if (we[p] && wa[p]==0) q <= wd[p];
 end
 assign rd = m[ra]; assign z=q;
endmodule
module p4(input clk, input [2:0] we, input [2:0][2:0] wa, input [7:0] d, input [2:0] ra, output [7:0] rd);
 logic [7:0] m [8];
 for (genvar p=0;p<3;p++) begin: g
  always_ff @(posedge clk) begin if (we[p]) m[wa[p]] <= d + 8'(p); if (we[2]) m[wa[2]^3'(p)] <= ~d; end
 end
 assign rd = m[ra];
endmodule
