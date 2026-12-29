module t #(parameter DIV=4)(input clk, rst, rx, input [7:0] txd, input txv, output logic tx, txr, output logic [7:0] rxd, output logic rxv, ferr);
 typedef enum logic [1:0] {IDLE, START, DATA, STOP} st_t; st_t rs, ts; logic [$clog2(DIV)-1:0] rc, tc; logic [2:0] rb, tb; logic [7:0] rsh, tsh; logic [1:0] sy;
 always_ff @(posedge clk) begin sy <= {sy[0], rx}; rxv <= 0;
  if (rst) begin rs <= IDLE; ferr <= 0; end else unique case (rs)
   IDLE: if (!sy[1]) begin rs <= START; rc <= DIV/2-1; end
   START: if (rc == 0) begin rs <= sy[1] ? IDLE : DATA; rc <= DIV-1; rb <= 0; end else rc <= rc - 1;
   DATA: if (rc == 0) begin rsh <= {sy[1], rsh[7:1]}; rc <= DIV-1; if (&rb) rs <= STOP; rb <= rb + 1; end else rc <= rc - 1;
   STOP: if (rc == 0) begin rs <= rs.next(); rxv <= sy[1]; ferr <= ~sy[1]; rxd <= rsh; end else rc--;
  endcase end
 always_ff @(posedge clk) if (rst) begin ts <= IDLE; tx <= 1; tc <= 0; end else begin
  if (tc != 0) tc <= tc - 1; else case (ts) IDLE: begin tx <= 1; if (txv) begin ts <= START; tsh <= txd; end end
   START: begin tx <= 0; tc <= DIV-1; tb <= 0; ts <= DATA; end
   DATA: begin {tsh, tx} <= {1'b0, tsh}; tc <= DIV-1; if (tb == 7) ts <= STOP; tb <= tb + 1; end
   STOP: begin tx <= 1; tc <= DIV-1; ts <= IDLE; end endcase end
 assign txr = ts == IDLE && tc == 0;
endmodule
