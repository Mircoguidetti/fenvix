// AHB-lite to APB bridge, verilog 95/2001 style with parameters and full_case
module s2 (hclk, hresetn, hsel, haddr, htrans, hwrite, hwdata, hreadyin, hready, hrdata, hresp, psel, penable, paddr, pwrite, pwdata, prdata, pready, pslverr);
 parameter NS = 4; input hclk, hresetn, hsel, hwrite, hreadyin, pready, pslverr; input [15:0] haddr; input [1:0] htrans; input [31:0] hwdata; input [32*NS-1:0] prdata; output hready, hresp; output [31:0] hrdata; output [NS-1:0] psel; output penable, pwrite; output [15:0] paddr; output [31:0] pwdata;
 localparam ST_IDLE = 3'd0, ST_SETUP = 3'd1, ST_ACC = 3'd2, ST_ERR = 3'd3, ST_W = 3'd4; reg [2:0] st, ns; reg [15:0] a; reg w; reg [31:0] wd, rd; reg [31:0] mx; integer k;
 always @(posedge hclk or negedge hresetn) if (!hresetn) st <= ST_IDLE; else st <= ns;
 wire go = hsel & hreadyin & htrans[1];
 always @(*) begin ns = st; case (st) /* synopsys full_case parallel_case */ ST_IDLE: if (go) ns = hwrite ? ST_W : ST_SETUP; ST_W: ns = ST_SETUP; ST_SETUP: ns = ST_ACC; ST_ACC: if (pready) ns = pslverr ? ST_ERR : go ? (hwrite ? ST_W : ST_SETUP) : ST_IDLE; ST_ERR: ns = ST_IDLE; endcase end
 always @(posedge hclk) begin if (go & hready) begin a <= haddr; w <= hwrite; end if (st == ST_W) wd <= hwdata; if (st == ST_ACC && pready) rd <= mx; end
 always @(prdata or a) begin mx = 32'h0; for (k = 0; k < NS; k = k + 1) if (a[13:12] == k) mx = mx | prdata[32*k +: 32]; end
 genvar g; generate for (g = 0; g < NS; g = g + 1) begin : gs assign psel[g] = (st == ST_SETUP || st == ST_ACC) && a[13:12] == g; end endgenerate
 assign penable = st == ST_ACC, paddr = a, pwrite = w, pwdata = wd, hready = st == ST_IDLE || (st == ST_ACC && pready && !pslverr), hrdata = (st == ST_ACC) ? mx : rd, hresp = st == ST_ERR || (st == ST_ACC && pready && pslverr);
endmodule
