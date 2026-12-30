module mD(input clk, input [2:0] we, input [2:0][2:0] wa, input [15:0] d, input [2:0] ra, output [15:0] rd, output [3:0] c);
 logic [15:0] m [8]; logic [3:0] n;  // the copies differ only by an if and by a shared signal
 for (genvar p=0;p<3;p++) begin: g
  if (p != 1) begin: a always_ff @(posedge clk) if (we[p] | we[1]) m[wa[p]] <= d; end
  else begin: b always_ff @(posedge clk) begin if (we[1] & we[0]) m[wa[2]] <= ~d; if (we[1]) n <= n + 1; end end
 end
 assign rd = m[ra]; assign c = n;
endmodule
