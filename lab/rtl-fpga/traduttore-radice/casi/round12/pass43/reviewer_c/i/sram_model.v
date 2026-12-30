// foundry SRAM behavioural model wrapper, 2-port register file, with specify and mask active low; ECC off
`celldefine
module TS1N_64X40 (CLK, CEB, WEB, A, D, BWEB, Q, SLP, TM);
 parameter numWord = 64, numBit = 40, numWordAddr = 6; 
 input CLK, CEB, WEB, SLP; input [numWordAddr-1:0] A; input [numBit-1:0] D, BWEB; input [1:0] TM; output [numBit-1:0] Q;
 reg [numBit-1:0] MEMORY [0:numWord-1]; reg [numBit-1:0] QL; reg CEBL, WEBL; reg [numWordAddr-1:0] AL; reg notif;
 integer b;
 always @(posedge CLK) begin : acc
  if (CEB === 1'b0 && SLP === 1'b0) begin
   if (WEB === 1'b0) begin for (b = 0; b < numBit; b = b + 1) if (!BWEB[b]) MEMORY[A][b] <= D[b]; 
`ifndef NOX
     QL <= {numBit{1'bx}};
`endif
   end else if (WEB === 1'b1) QL <= MEMORY[A];
  end else if (^A === 1'bx) QL <= {numBit{1'bx}};
 end
 assign #0.1 Q = SLP ? {numBit{1'b0}} : QL;
 specify specparam tCD = 0.35; (posedge CLK => (Q : 40'bx)) = (tCD, tCD); $setuphold(posedge CLK, A, 0.05, 0.02, notif); $width(posedge CLK, 0.1); endspecify
endmodule
`endcelldefine
module memwrap #(parameter DEPTH = 256, WIDTH = 80, parameter MEMDEPTH = 64, MEMW = 40) (input clk, input cs, we, input [$clog2(DEPTH)-1:0] addr, input [WIDTH-1:0] wdata, input [WIDTH/8-1:0] wbe, output [WIDTH-1:0] rdata, input slp);
 localparam ND = DEPTH / MEMDEPTH, NW = WIDTH / MEMW; localparam AB = $clog2(MEMDEPTH);
 reg [$clog2(ND)-1:0] bsel; wire [WIDTH-1:0] q [0:ND-1]; wire [WIDTH-1:0] bweb; genvar d, w, i;
 generate for (i = 0; i < WIDTH; i = i + 1) assign bweb[i] = ~wbe[i/8]; 
 for (d = 0; d < ND; d = d + 1) begin : gd for (w = 0; w < NW; w = w + 1) begin : gw
  TS1N_64X40 u_m (.CLK(clk), .CEB(~(cs && addr[AB +: $clog2(ND)] == d)), .WEB(~we), .A(addr[AB-1:0]), .D(wdata[w*MEMW +: MEMW]), .BWEB(bweb[w*MEMW +: MEMW]), .Q(q[d][w*MEMW +: MEMW]), .SLP(slp), .TM(2'b01)); end end endgenerate
 always @(posedge clk) if (cs & ~we) bsel <= addr[AB +: $clog2(ND)];
 assign rdata = q[bsel];
endmodule
