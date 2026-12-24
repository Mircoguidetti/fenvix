// Sits between the shell's OCL port (AXI-Lite, 32 bit) and the OCL port of the CL. Accesses to BASE .. BASE + 0x1FF go to the
// registers of the exchange, everything else passes through unchanged, response code included. The CL behind it is not modified.
//
// One transaction at a time. When a read is taken (ARVALID and ARREADY) it waits for every write that has shown up by then, that cycle
// included, even if only one half (address or data) is there yet: the shell builds both halves from one PCIe write, so the other half
// never depends on that read. Those are two writes at most, the one in progress and one held by the shell; later writes wait for the
// read. A read held back behind another read is not taken yet: writes that show up meanwhile go before it.
// A write to the exchange with a partial WSTRB does nothing; a read returns the whole aligned word.
module exchange_ocl_tap #(
  parameter logic [31:0] BASE = 32'h200        // aligned to 0x200
) (
  input  logic        clk, rst,
  // from the shell
  input  logic [31:0] s_awaddr, input logic s_awvalid, output logic s_awready,
  input  logic [31:0] s_wdata, input logic [3:0] s_wstrb, input logic s_wvalid, output logic s_wready,
  output logic [1:0]  s_bresp, output logic s_bvalid, input logic s_bready,
  input  logic [31:0] s_araddr, input logic s_arvalid, output logic s_arready,
  output logic [31:0] s_rdata, output logic [1:0] s_rresp, output logic s_rvalid, input logic s_rready,
  // to the rest of the CL
  output logic [31:0] m_awaddr, output logic m_awvalid, input logic m_awready,
  output logic [31:0] m_wdata, output logic [3:0] m_wstrb, output logic m_wvalid, input logic m_wready,
  input  logic [1:0]  m_bresp, input logic m_bvalid, output logic m_bready,
  output logic [31:0] m_araddr, output logic m_arvalid, input logic m_arready,
  input  logic [31:0] m_rdata, input logic [1:0] m_rresp, input logic m_rvalid, output logic m_rready,
  // to the registers of fnxs_exchange: one request per cycle, answer on the next cycle
  output logic        c_req, c_we, output logic [6:0] c_addr, output logic [31:0] c_wd, input logic [31:0] c_rd
);
  typedef enum logic [2:0] {IDLE, OWN, OWN_DATA, PASS_WRITE, PASS_READ, ANSWER_WRITE, ANSWER_READ} state_t;
  state_t st;
  logic   aw_here, w_here, ar_here;            // what the shell has sent and is not finished yet
  logic [1:0] ahead;                           // writes that go before the read that is here (set when it is taken)
  wire    own_w = m_awaddr[31:9] == BASE[31:9];
  wire    own_r = m_araddr[31:9] == BASE[31:9];

  wire    write_one = aw_here || w_here || s_awvalid || s_wvalid;
  wire    write_two = (aw_here && s_awvalid) || (w_here && s_wvalid);
  wire    write_ends = st == ANSWER_WRITE && s_bready;
  wire    read_goes = ar_here && ahead == 2'd0;

  assign s_awready = !aw_here && !rst;
  assign s_wready  = !w_here && !rst;
  assign s_arready = !ar_here && !rst;
  assign s_bvalid  = st == ANSWER_WRITE;
  assign s_rvalid  = st == ANSWER_READ;
  assign m_bready  = st == PASS_WRITE;
  assign m_rready  = st == PASS_READ;
  assign c_req     = st == OWN;
  assign c_wd      = m_wdata;

  always_ff @(posedge clk) begin
    if (rst) begin
      st <= IDLE; aw_here <= 1'b0; w_here <= 1'b0; ar_here <= 1'b0;
      m_awvalid <= 1'b0; m_wvalid <= 1'b0; m_arvalid <= 1'b0;
    end else begin
      if (s_awvalid && s_awready) begin aw_here <= 1'b1; m_awaddr <= s_awaddr; end
      if (s_wvalid && s_wready) begin w_here <= 1'b1; m_wdata <= s_wdata; m_wstrb <= s_wstrb; end
      if (s_arvalid && s_arready) begin
        ar_here <= 1'b1; m_araddr <= s_araddr; ahead <= 2'(write_one) + 2'(write_two) - 2'(write_ends);
      end else if (write_ends && ahead != 2'd0) ahead <= ahead - 2'd1;
      if (m_awready) m_awvalid <= 1'b0;
      if (m_wready) m_wvalid <= 1'b0;
      if (m_arready) m_arvalid <= 1'b0;
      case (st)
        IDLE:
          if (read_goes) begin
            c_we <= 1'b0; c_addr <= m_araddr[8:2]; s_rresp <= 2'b00;
            if (!own_r) begin m_arvalid <= 1'b1; st <= PASS_READ; end
            else st <= OWN;
          end else if (aw_here && w_here) begin
            c_we <= 1'b1; c_addr <= m_awaddr[8:2]; s_bresp <= 2'b00;
            if (!own_w) begin m_awvalid <= 1'b1; m_wvalid <= 1'b1; st <= PASS_WRITE; end
            else st <= m_wstrb == 4'hF ? OWN : ANSWER_WRITE;
          end
        OWN: st <= c_we ? ANSWER_WRITE : OWN_DATA;
        OWN_DATA: begin s_rdata <= c_rd; st <= ANSWER_READ; end
        PASS_WRITE: if (m_bvalid) begin s_bresp <= m_bresp; st <= ANSWER_WRITE; end
        PASS_READ: if (m_rvalid) begin s_rdata <= m_rdata; s_rresp <= m_rresp; st <= ANSWER_READ; end
        ANSWER_WRITE: if (s_bready) begin aw_here <= 1'b0; w_here <= 1'b0; st <= IDLE; end
        ANSWER_READ: if (s_rready) begin ar_here <= 1'b0; st <= IDLE; end
        default: st <= IDLE;
      endcase
    end
  end
endmodule
