interface ifc; logic [1:0] rx_int; wire [1:0] rx; bit drive_rx; assign rx = drive_rx ? rx_int : 'z; endinterface
interface ifd; logic [1:0] rx_int; wire [1:0] rx; bit drive_rx; assign rx = drive_rx ? rx_int : 'z; endinterface
interface pic; logic [1:0] d; endinterface
module ti(input clk, input [7:0] src, output [7:0] observed, arr, pr);
  ifd array_if[3:0] ();
  for (genvar i = 0; i < 4; i++) begin : gen
    ifc u_if (); pic p_if ();
    assign u_if.drive_rx = 0; assign u_if.rx_int = 0; assign array_if[i].drive_rx = 0; assign array_if[i].rx_int = 0;
    assign u_if.rx = src[i*2 +: 2]; assign observed[i*2 +: 2] = u_if.rx;
    assign array_if[i].rx = src[i*2 +: 2]; assign arr[i*2 +: 2] = array_if[i].rx;
    always @* begin p_if.d = src[i] ? src[i*2 +: 2] : 'z; p_if.d = src[i*2 +: 2] ^ 2'(i); end
    assign pr[i*2 +: 2] = p_if.d;
  end
endmodule
