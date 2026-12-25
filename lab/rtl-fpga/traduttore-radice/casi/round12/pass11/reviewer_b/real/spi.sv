// top=top clocks=clk=2,sck=10
module spi_slave(input sck, csn, mosi, input clk, rst_n, output tri1 miso, output logic [15:0] rxd, output logic rxv, input [15:0] txd);
 logic [15:0] sh; logic [3:0] c; logic mo, oe; logic tgl; logic [2:0] ts;
 always_ff @(posedge sck or posedge csn) if (csn) begin c<=0; end else begin c<=c+1; sh<={sh[14:0],mosi}; end
 always_ff @(posedge sck or negedge rst_n) if (!rst_n) begin tgl<=0; rxd<=0; end else if (!csn && c==15) begin tgl<=~tgl; rxd<={sh[14:0],mosi}; end
 always_ff @(negedge sck or posedge csn) if (csn) mo<=0; else mo<=txd[4'd15-c];
 assign miso = csn ? 1'bz : mo;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) ts<=0; else ts<={ts[1:0],tgl}; assign rxv=ts[2]^ts[1];
endmodule
module top(input sck, clk, csn, mosi, rst_n, input [15:0] txd, output miso, output [15:0] rxd, output rxv, output logic [15:0] cap);
 spi_slave u(.*); always_ff @(posedge clk) if (rxv) cap<=rxd;
endmodule
