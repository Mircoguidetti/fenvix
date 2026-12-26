// a peripheral on a bus: its page is in the high bits of the address
module page(input clk, input rst_n, input psel, input pwrite, input [31:0] paddr, input [31:0] pwdata, output logic [31:0] ctrl, output logic hit);
 localparam [19:0] PAGE = 20'h40021; wire sel = psel && paddr[31:12] == PAGE; assign hit = sel;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) ctrl<='0; else if(sel && pwrite) ctrl<=pwdata;
endmodule
