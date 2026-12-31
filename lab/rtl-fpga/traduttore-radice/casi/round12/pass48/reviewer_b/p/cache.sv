// 4 way 64 set cache tag/data with plru and valid array
module t(input clk, rst, input req, wr, input [31:0] a, input [31:0] wd, input [3:0] be, output logic hit, output logic [31:0] rd, output logic miss, input fill, input [255:0] fd, output logic wb, output logic [255:0] wbd, output logic [31:0] wba);
  logic [20:0] tag[64][4]; logic v[64][4], dty[64][4]; logic [255:0] dat[64][4]; logic [2:0] plru[64];
  wire [5:0] ix=a[10:5]; wire [2:0] w=a[4:2]; logic [1:0] way, vic; logic [3:0] h;
  always_comb begin for (int i=0;i<4;i++) h[i] = v[ix][i] && tag[ix][i]==a[31:11]; way = {h[3]|h[2], h[3]|h[1]}; vic = plru[ix][0] ? {1'b1,plru[ix][2]} : {1'b0,plru[ix][1]}; hit = req & |h; miss = req & ~|h; rd = dat[ix][way][w*32+:32]; wb = miss & dty[ix][vic] & v[ix][vic]; wbd = dat[ix][vic]; wba = {tag[ix][vic],ix,5'b0}; end
  always_ff @(posedge clk) if (rst) begin for (int s=0;s<64;s++) begin plru[s]<=0; for (int k=0;k<4;k++) begin v[s][k]<=0; dty[s][k]<=0; end end end else begin
    if (hit) begin plru[ix][0] <= ~way[1]; plru[ix][1+way[1]] <= ~way[0]; if (wr) begin dty[ix][way]<=1; for (int b=0;b<4;b++) if (be[b]) dat[ix][way][w*32+b*8+:8] <= wd[b*8+:8]; end end
    else if (miss & fill) begin v[ix][vic]<=1; dty[ix][vic]<=0; tag[ix][vic]<=a[31:11]; dat[ix][vic]<=fd; end end
endmodule
