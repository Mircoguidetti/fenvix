module picoN #(parameter N=16)(input clk, resetn, input [N-1:0] mem_ready, input [31:0] mem_rdata, input [N-1:0][31:0] irq, output [N-1:0] mem_valid, output [N-1:0][31:0] mem_addr, mem_wdata, output [N-1:0] trap);
 for (genvar i=0;i<N;i++) begin : g
  picorv32 #(.ENABLE_MUL(1), .ENABLE_IRQ(1), .COMPRESSED_ISA(1)) c(.clk, .resetn, .mem_valid(mem_valid[i]), .mem_ready(mem_ready[i]), .mem_rdata(mem_rdata ^ 32'(i)), .mem_addr(mem_addr[i]), .mem_wdata(mem_wdata[i]), .trap(trap[i]), .irq(irq[i]));
 end
endmodule
