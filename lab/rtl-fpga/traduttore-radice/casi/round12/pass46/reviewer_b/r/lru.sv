module lru #(parameter WAYS=4, SETS=8, TAG=10) (clk, rst, req, wr, addr, wdata, hit, rdata, evict, evtag);
  localparam IW=$clog2(SETS), WW=$clog2(WAYS); input clk, rst, req, wr; input [TAG+IW-1:0] addr; input [31:0] wdata; output reg hit; output reg [31:0] rdata; output reg evict; output reg [TAG-1:0] evtag;
  reg [31:0] data [0:SETS*WAYS-1]; reg [TAG-1:0] tags [0:SETS-1][0:WAYS-1]; reg [WAYS-1:0] val [0:SETS-1], dirty [0:SETS-1]; reg [WW-1:0] age [0:SETS-1][0:WAYS-1];
  wire [IW-1:0] s = addr[IW-1:0]; wire [TAG-1:0] t = addr >> IW; reg h; reg [WW-1:0] w, v; integer i, j;
  always @* begin h = 0; w = 0; v = 0; for (i=0;i<WAYS;i=i+1) begin if (val[s][i] && tags[s][i] == t) begin h = 1; w = i; end if (age[s][i] == WAYS-1) v = i; end
    for (i=WAYS-1;i>=0;i=i-1) if (!val[s][i]) v = i; if (!h) w = v; end
  always @(posedge clk) if (rst) begin for (i=0;i<SETS;i=i+1) begin val[i] <= 0; dirty[i] <= 0; for (j=0;j<WAYS;j=j+1) age[i][j] <= j; end hit <= 0; evict <= 0; end
   else begin hit <= req & h; evict <= 0; if (req) begin rdata <= data[{s,w}]; if (wr) data[{s,w}] <= wdata; if (wr) dirty[s][w] <= 1; else if (!h) dirty[s][w] <= 0; val[s][w] <= 1'b1; tags[s][w] <= t;
     if (!h) begin evict <= val[s][w] & dirty[s][w]; evtag <= tags[s][w]; end
     for (j=0;j<WAYS;j=j+1) if (j == w) age[s][j] <= 0; else if (age[s][j] < age[s][w]) age[s][j] <= age[s][j] + 1; end end
endmodule
