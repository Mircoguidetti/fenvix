module t(input clk, input rst_n, input start, input signed [15:0] x, input signed [15:0] c, input [1:0] rm, output logic signed [15:0] y, output logic v);
  logic signed [15:0] dl[8]; logic signed [35:0] acc; logic [2:0] i; logic run; logic signed [35:0] r;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin run <= 0; i <= 0; acc <= 0; v <= 0; dl <= '{default: '0}; end else begin v <= 0; if (start && !run) begin run <= 1; i <= 0; acc <= 0; dl[0] <= x; dl[1:7] <= dl[0:6]; end else if (run) begin acc <= acc + 36'(dl[i] * c); i <= i + 1; if (&i) begin run <= 0; v <= 1; end end end
  always_comb begin r = acc; unique case (rm) 0: r = acc; 1: r = acc + 36'sd16384; 2: r = acc + (acc < 0 ? 36'sd32767 : 36'sd0); 3: r = acc + 36'(acc[15]); endcase r = r >>> 15; if (r > 32767) y = 32767; else if (r < -32768) y = -32768; else y = r[15:0]; end
endmodule
