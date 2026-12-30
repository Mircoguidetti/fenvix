module uart #(parameter DIV=3) (input clk, input rst_n, input rx, output reg tx, input [7:0] td, input ts, output reg tb, output reg [7:0] rd, output reg rv, output reg fe);
 localparam [2:0] I=3'b001, D=3'b010, S=3'b100; reg [2:0] st; reg [7:0] sr; reg [2:0] n; reg [3:0] c; reg r1, r2; reg [9:0] ts_r; reg [3:0] tn; reg [3:0] tc;
 task tick; output t; begin t = (c == DIV-1); c = (c == DIV-1) ? 0 : c + 1; end endtask
 reg t;
 always @(posedge clk or negedge rst_n) begin if (~rst_n) begin st <= I; c = 0; n <= 0; rv <= 0; fe <= 0; {r2, r1} <= 2'b11; end else begin {r2, r1} <= {r1, rx}; rv <= 0;
  case (1'b1) st[0]: if (!r2) begin c = 0; st <= D; n <= 0; end else c = 0; st[1]: begin tick(t); if (t) begin sr <= {r2, sr[7:1]}; n <= n + 1; if (&n) st <= S; end end st[2]: begin tick(t); if (t) begin rv <= r2; fe <= ~r2; rd <= sr; st <= I; end end endcase end end
 always @(posedge clk or negedge rst_n) if (~rst_n) begin tb <= 0; tx <= 1; ts_r <= ~0; tn <= 0; tc <= 0; end else if (!tb) begin if (ts) begin ts_r <= {1'b1, td, 1'b0}; tb <= 1; tn <= 10; tc <= 0; end end else begin tx <= ts_r[0]; if (tc == DIV-1) begin tc <= 0; ts_r <= {1'b1, ts_r[9:1]}; tn <= tn - 1; if (tn == 1) tb <= 0; end else tc <= tc + 1; end
endmodule
