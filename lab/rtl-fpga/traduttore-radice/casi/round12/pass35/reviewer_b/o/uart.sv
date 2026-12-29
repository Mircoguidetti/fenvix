module uart #(parameter DIV = 868)(input logic clk, rst, rx, input logic par_en, output logic [7:0] data, output logic valid, ferr, perr);
  typedef enum logic [2:0] {IDLE, START, BITS, PAR, STOP} st_t; st_t st;
  logic [$clog2(DIV)-1:0] c; logic [2:0] n; logic [1:0] s; logic p;
  always_ff @(posedge clk) s <= {s[0], rx};
  always_ff @(posedge clk) begin
    valid <= 0;
    if (rst) begin st <= IDLE; c <= 0; n <= 0; ferr <= 0; perr <= 0; p <= 0; end
    else unique case (st)
      IDLE: if (!s[1]) begin st <= START; c <= 0; end
      START: if (c == DIV/2 - 1) begin c <= 0; n <= 0; p <= 0; st <= s[1] ? IDLE : BITS; end else c <= c + 1;
      BITS: if (c == DIV - 1) begin c <= 0; data[n] <= s[1]; p <= p ^ s[1]; n <= n + 1; if (&n) st <= par_en ? PAR : STOP; end else c <= c + 1;
      PAR: if (c == DIV - 1) begin c <= 0; perr <= p != s[1]; st <= STOP; end else c <= c + 1;
      STOP: if (c == DIV - 1) begin c <= 0; ferr <= !s[1]; valid <= s[1] && !perr; st <= IDLE; end else c <= c + 1;
      default: st <= IDLE;
    endcase
  end
endmodule
