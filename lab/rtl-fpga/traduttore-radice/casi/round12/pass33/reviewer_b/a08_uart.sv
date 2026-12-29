module t #(parameter DIV = 10)(input clk, rst, rx, input [7:0] td, input tv, output logic tr, tx, output logic [7:0] rd, output logic rv, fe);
  logic [$clog2(DIV)-1:0] tc, rc; logic [9:0] ts; logic [3:0] tn, rn; logic [2:0] sy; logic [7:0] rs; enum {IDLE, START, DATA, STOP} st, nx;
  assign tr = tn == 0; assign tx = tr | ts[0];
  always_ff @(posedge clk) if (rst) begin tn <= 0; tc <= 0; ts <= '1; end else if (tr) begin if (tv) begin ts <= {1'b1, td, 1'b0}; tn <= 10; tc <= DIV-1; end end
    else if (tc != 0) tc <= tc - 1; else begin tc <= DIV-1; tn <= tn - 1; ts <= {1'b1, ts[9:1]}; end
  always_comb begin nx = st; case (st) IDLE: if (!sy[2]) nx = START; START: if (rc == 0) nx = sy[2] ? IDLE : DATA; DATA: if (rc == 0 && rn == 7) nx = STOP; STOP: if (rc == 0) nx = IDLE; endcase end
  always_ff @(posedge clk) begin sy <= {sy[1:0], rx}; rv <= 0; if (rst) begin st <= IDLE; sy <= '1; rc <= 0; rn <= 0; fe <= 0; end else begin st <= nx;
    if (st == IDLE) rc <= DIV/2; else if (rc == 0) rc <= DIV-1; else rc <= rc - 1'b1;
    if (st == START) rn <= 0; if (st == DATA && rc == 0) begin rs[rn[2:0]] <= sy[2]; rn <= rn + 1; end if (st == STOP && rc == 0) begin rv <= sy[2]; fe <= !sy[2]; rd <= rs; end end end
endmodule
