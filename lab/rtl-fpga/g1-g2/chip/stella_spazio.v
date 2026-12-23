// Chip di prova di G1 (revisore esterno del giro 16): `always @(* )` con uno spazio è la lista di sensibilità, non un
// attributo: prima G1 lo prendeva per un attributo fino al primo `*)` del file e toglieva righe di codice.
module rc(clk, rst, we, addr, wdata, q, p);
  input clk, rst, we;
  input [31:0] addr;
  input [7:0] wdata;
  output [7:0] q, p;
  reg [7:0] q = 8'h00;
  reg [7:0] p = 8'h00;
  reg [7:0] w;
  always @(* ) begin
    w = wdata;
  end
  always @(posedge clk)
    if (rst) begin q <= 8'h00; p <= 8'h00; end
    else begin
      // registro dei dati,
      if (we && addr == 32'h4000_0010) q <= w;
      // registro di controllo,
      if (we && addr == 32'h4000_0014) p <= w;
    end
  reg [7:0] z = 8'h00;
  always @(posedge clk) begin
    (* full_case, parallel_case *)
    case (wdata[1:0])
      2'd0: z <= 8'h01;
      2'd1: z <= 8'h02;
      2'd2: z <= 8'h03;
      2'd3: z <= 8'h04;
    endcase
  end
endmodule
