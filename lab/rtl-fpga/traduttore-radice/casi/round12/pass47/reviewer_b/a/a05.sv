// AHB to APB bridge with three slaves, wait states, timeout
module a05 (input wire hclk, input wire hresetn, input wire hsel, input wire [15:0] haddr, input wire [1:0] htrans, input wire hwrite, input wire [2:0] hsize, input wire [31:0] hwdata, input wire hready_in,
  output reg hready, output reg hresp, output reg [31:0] hrdata, output reg [2:0] psel, output reg penable, output reg pwrite, output reg [11:0] paddr, output reg [31:0] pwdata, output reg [3:0] pstrb, input wire [2:0] pready, input wire [95:0] prdata, input wire [2:0] pslverr);
  localparam [2:0] IDLE = 0, WAITW = 1, SETUP = 2, ACC = 3, ERR1 = 4, ERR2 = 5;
  reg [2:0] st, stn; reg [4:0] to; reg [15:0] a; reg w; reg [2:0] sz;
  wire acc = hsel & hready_in & htrans[1];
  wire [1:0] sl = a[13:12];
  wire rdy = pready[sl], err = pslverr[sl];
  always @(*) begin stn = st; case (st) IDLE: if (acc) stn = hwrite ? WAITW : SETUP; WAITW: stn = SETUP; SETUP: stn = sl == 3 ? ERR1 : ACC;
      ACC: if (to == 5'd20) stn = ERR1; else if (rdy) stn = err ? ERR1 : acc ? (hwrite ? WAITW : SETUP) : IDLE; ERR1: stn = ERR2; ERR2: stn = acc ? (hwrite ? WAITW : SETUP) : IDLE; default: stn = IDLE; endcase end
  always @(posedge hclk or negedge hresetn) if (!hresetn) begin st <= IDLE; to <= 0; a <= 0; w <= 0; sz <= 0; pwdata <= 0; end else begin st <= stn; to <= st == ACC ? to + 5'd1 : 5'd0; if (acc && (st == IDLE || st == ERR2 || st == ACC && rdy)) begin a <= haddr; w <= hwrite; sz <= hsize; end if (st == WAITW) pwdata <= hwdata; end
  always @(*) begin psel = 3'b0; if (st == SETUP || st == ACC) psel[sl] = 1'b1; penable = st == ACC; pwrite = w; paddr = a[11:0]; pstrb = !w ? 4'h0 : sz == 0 ? 4'h1 << a[1:0] : sz == 1 ? (a[1] ? 4'hc : 4'h3) : 4'hf;
    hready = st == IDLE | st == ERR2 | (st == ACC & rdy & ~err & to != 20); hresp = st == ERR1 | st == ERR2; hrdata = prdata >> (32 * sl); end
endmodule
