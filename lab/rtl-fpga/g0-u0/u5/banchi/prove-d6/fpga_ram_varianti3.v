module fpga_ram(
  PortAClk,
  PortAAddr,
  PortADataIn,
  PortAWriteEnable,
//  PortAChipEnable,
  PortADataOut
);

parameter  DATAWIDTH = 2;
parameter  ADDRWIDTH = 2;

input                     PortAClk;
input   [(ADDRWIDTH-1):0] PortAAddr;
input   [(DATAWIDTH-1):0] PortADataIn;
input                     PortAWriteEnable;
//input                     PortAChipEnable;
output  [(DATAWIDTH-1):0] PortADataOut; 

parameter  MEMDEPTH = 2**(ADDRWIDTH);

reg [(DATAWIDTH-1):0] mem [(MEMDEPTH-1):0] /* synthesis syn_ramstyle = "no_rw_check" */;
reg [(DATAWIDTH-1):0] PortADataOut;

always @(posedge PortAClk)
begin
  if(PortAWriteEnable)
  begin
    mem[PortAAddr]  <= PortADataIn;
    PortADataOut    <= PortADataIn;
  end
  else
  begin
    PortADataOut    <= mem[PortAAddr];
  end
end

//wire [(DATAWIDTH-1):0] tt;
//assign t = mem[PortAAddr];
//always @(posedge PortAClk)
//begin
//  if(PortAWriteEnable)
//  begin
//    PortADataOut    <= PortADataIn;
//  end
//  else
//  begin
//    PortADataOut    <= mem[PortAAddr];
//  end
//end

endmodule
module cima(input clk, input [7:0] a, input w, input [47:0] d, input [41:0] d2, input [3:0] d3, output [47:0] q1, output [41:0] q2, output [3:0] q3);
  fpga_ram #(.DATAWIDTH(48),.ADDRWIDTH(8)) r1(.PortAClk(clk),.PortAAddr(a),.PortADataIn(d),.PortAWriteEnable(w),.PortADataOut(q1));
  fpga_ram #(.DATAWIDTH(42),.ADDRWIDTH(8)) r2(.PortAClk(clk),.PortAAddr(a),.PortADataIn(d2),.PortAWriteEnable(w),.PortADataOut(q2));
  fpga_ram #(.DATAWIDTH(4),.ADDRWIDTH(8)) r3(.PortAClk(clk),.PortAAddr(a),.PortADataIn(d3),.PortAWriteEnable(w),.PortADataOut(q3));
endmodule
