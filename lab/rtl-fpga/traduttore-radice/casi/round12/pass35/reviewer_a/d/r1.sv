module t(input clk, input rst_n, input [7:0] d, input wr, input rd, output reg [7:0] q, output full, output empty, output reg [8:0] cnt);
// fifo with array element valid flags and pointers inside array
reg [7:0] mem [0:7]; reg [3:0] ptr [0:1]; wire [3:0] w=ptr[0], r=ptr[1]; assign full=(w-r)==8; assign empty=w==r;
always @(posedge clk or negedge rst_n) if(!rst_n) begin ptr[0]<=0; ptr[1]<=0; cnt<=0; end else begin if(wr&&!full) begin mem[w[2:0]]<=d; ptr[0]<=w+1; end if(rd&&!empty) begin q<=mem[r[2:0]]; ptr[1]<=r+1; end case({wr&&!full,rd&&!empty}) 2'b10: cnt<=cnt+1; 2'b01: cnt<=cnt-1; endcase end
endmodule
