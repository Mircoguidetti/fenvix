module cache(input clk, input rst, input req, input we, input [31:0] addr, input [31:0] wdata, input [3:0] be, output logic [31:0] rdata, output logic hit, output logic miss, input fill, input [127:0] fdata, input flush);
 typedef struct packed { logic v; logic d; logic [21:0] tag; } tag_t;
 tag_t tags[64]; logic [127:0] data[64];
 wire [5:0] ix = addr[9:4]; wire [21:0] tg = addr[31:10]; wire [1:0] wo = addr[3:2];
 tag_t cur; assign cur = tags[ix]; assign hit = req & cur.v & (cur.tag==tg); assign miss = req & ~hit;
 assign rdata = hit ? data[ix][wo*32 +: 32] : 32'hDEAD_BEEF;
 always_ff @(posedge clk) if(rst|flush) for(int i=0;i<64;i++) tags[i].v<=0;
  else if(miss & fill) tags[ix] <= '{v:1, d:0, tag:tg}; else if (hit & we) tags[ix].d <= 1;
 always_ff @(posedge clk) if(miss & fill) data[ix]<=fdata; else if(hit&we) for(int b=0;b<4;b++) if(be[b]) data[ix][(wo*4+b)*8 +: 8] <= wdata[b*8 +: 8];
endmodule
