module tc_sram #(parameter int unsigned NumWords=32'd64,DataWidth=32'd32,ByteWidth=32'd8,NumPorts=32'd2,Latency=32'd1,parameter SimInit="none",
 parameter int unsigned AddrWidth=(NumWords>32'd1)?$clog2(NumWords):32'd1,BeWidth=(DataWidth+ByteWidth-32'd1)/ByteWidth,parameter type addr_t=logic[AddrWidth-1:0],data_t=logic[DataWidth-1:0],be_t=logic[BeWidth-1:0])
 (input logic clk_i,rst_ni,input logic[NumPorts-1:0] req_i,we_i,input addr_t[NumPorts-1:0] addr_i,input data_t[NumPorts-1:0] wdata_i,input be_t[NumPorts-1:0] be_i,output data_t[NumPorts-1:0] rdata_o);
 data_t sram[NumWords-1:0]; addr_t[NumPorts-1:0] r_addr_q; data_t init_val[NumWords-1:0]; initial begin for(int unsigned i=0;i<NumWords;i++) init_val[i]={DataWidth{1'b0}}; end
 data_t[NumPorts-1:0][Latency-1:0] rdata_q,rdata_d;
 if(Latency==32'd0) begin:gen_no assign rdata_o='0; end else begin:gen_read
  always_comb for(int unsigned i=0;i<NumPorts;i++) rdata_o[i]=rdata_q[i][0];
  for(genvar i=0;i<NumPorts;i++) begin:p_rd always_ff @(posedge clk_i or negedge rst_ni) if(!rst_ni) for(int unsigned j=0;j<Latency;j++) rdata_q[i][j]<=init_val[{AddrWidth{1'b0}}]; else rdata_q[i]<=rdata_d[i];
   always_comb begin rdata_d[i]=rdata_q[i]; if(Latency>1) rdata_d[i]=rdata_q[i]>>DataWidth; rdata_d[i][Latency-1]=(req_i[i]&&!we_i[i])?sram[addr_i[i]]:sram[r_addr_q[i]]; end end end
 always_ff @(posedge clk_i or negedge rst_ni) if(!rst_ni) begin sram<=init_val; for(int i=0;i<NumPorts;i++) r_addr_q[i]<={AddrWidth{1'b0}}; end
  else for(int unsigned i=0;i<NumPorts;i++) if(req_i[i]) begin if(we_i[i]) begin for(int unsigned j=0;j<BeWidth;j++) if(be_i[i][j]) sram[addr_i[i]][j*ByteWidth+:ByteWidth]<=wdata_i[i][j*ByteWidth+:ByteWidth]; end else r_addr_q[i]<=addr_i[i]; end
endmodule
module p1(input clk,rn,input [1:0] rq,we,input [1:0][4:0] a,input [1:0][15:0] d,input [1:0][1:0] be,output [1:0][15:0] q); tc_sram #(.NumWords(32),.DataWidth(16),.Latency(2)) u(clk,rn,rq,we,a,d,be,q); endmodule
