module lockreg(input clk, rst_n, input we, input [31:0] addr, wdata, output reg [31:0] rdata, output reg unlocked, output reg [31:0] ctrl, baud, irqen);
  localparam BASE=32'h4000_1000;
  always @(posedge clk or negedge rst_n) if(!rst_n) begin ctrl<=0; baud<=32'd868; irqen<=0; end else if(we) case(addr)
    BASE+32'h00: ctrl<=wdata; BASE+32'h04: baud<=wdata; BASE+32'h08: irqen<=wdata; BASE+32'h10: ctrl<=ctrl|wdata; BASE+32'h14: ctrl<=ctrl&~wdata; BASE+32'h18: irqen<=irqen|wdata; BASE+32'h1c: irqen<=irqen&~wdata; default:; endcase
  always @(posedge clk or negedge rst_n) if(!rst_n) unlocked<=0; else if(we && addr==BASE+32'h20 && wdata==32'h1ACC_E551) unlocked<=1; else if(we && addr==BASE+32'h24) unlocked<=0;
  always @* case(addr) BASE: rdata=ctrl; BASE+4: rdata=baud; BASE+8: rdata=irqen; BASE+32'h28: rdata=32'h0102_0304; BASE+32'h2c: rdata=32'hCAFE_0001; default: rdata=0; endcase
endmodule
