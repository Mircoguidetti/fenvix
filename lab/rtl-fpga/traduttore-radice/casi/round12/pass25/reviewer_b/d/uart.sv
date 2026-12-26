module top #(parameter CLK = 1_000_000, BAUD = 115200, parameter PAR = "EVEN")(input clk, rst, input [7:0] d, input v, output r, output logic tx, output logic [7:0] rxd, output logic rxv);
  localparam DIV = CLK / BAUD; localparam W = $clog2(DIV + 1); 
  typedef enum {IDLE, START, DATA, PARITY, STOP} st_e; st_e st, st_n; logic [W-1:0] c; logic [2:0] n; logic [7:0] sh; logic p;
  wire tk = c == W'(DIV - 1); assign r = st == IDLE;
  always_comb begin st_n = st; unique case (st) IDLE: if (v) st_n = START; START: if (tk) st_n = DATA; DATA: if (tk && n == 7) st_n = PAR == "NONE" ? STOP : PARITY; PARITY: if (tk) st_n = STOP; STOP: if (tk) st_n = IDLE; endcase end
  always_ff @(posedge clk) begin
    st <= st_n; c <= tk || st == IDLE ? '0 : c + 1'b1;
    if (st == IDLE && v) begin sh <= d; p <= PAR == "EVEN" ? ^d : ~^d; n <= 0; end
    if (st == DATA && tk) begin sh <= sh >> 1; n <= n + 1; end
    if (rst) st <= IDLE;
  end
  always_comb case (st) START: tx = 0; DATA: tx = sh[0]; PARITY: tx = p; default: tx = 1; endcase
  logic [3:0] rc; logic [10:0] rs; logic [W:0] rb; logic busy;
  always_ff @(posedge clk) if (rst) begin busy <= 0; rxv <= 0; end else begin rxv <= 0;
    if (!busy) begin if (!tx) begin busy <= 1; rb <= DIV / 2; rc <= 0; end end
    else if (rb == 0) begin rb <= DIV - 1; rs <= {tx, rs[$high(rs):1]}; rc <= rc + 1; if (rc == 10) begin busy <= 0; rxv <= ^rs[10:2] == 0; rxd <= rs[9:2]; end end else rb <= rb - 1; end
endmodule
