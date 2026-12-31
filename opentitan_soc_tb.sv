
`timescale 1ns/1ps

module opentitan_soc_tb;

    logic clk;
    logic reset;
    logic write_enable;

    logic [7:0] address;
    logic [31:0] write_data;

    logic [31:0] read_data;
    logic [7:0] gpio_out;
    logic security_alert;

    opentitan_soc uut (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .address(address),
        .write_data(write_data),
        .read_data(read_data),
        .gpio_out(gpio_out),
        .security_alert(security_alert)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("opentitan_waveform.vcd");
        $dumpvars(0, opentitan_soc_tb);

        clk = 0;
        reset = 1;
        write_enable = 0;
        address = 0;
        write_data = 0;

        #10;
        reset = 0;

        // GPIO test
        #10;
        write_enable = 1;
        address = 8'h00;
        write_data = 32'h000000AA;

        #10;
        write_enable = 0;
        $display("GPIO Output = %h", gpio_out);

        // Valid security key test
        #10;
        write_enable = 1;
        address = 8'h04;
        write_data = 32'hDEADBEEF;

        #10;
        write_enable = 0;
        $display("Security Alert = %b", security_alert);

        // Invalid security key test
        #10;
        write_enable = 1;
        address = 8'h04;
        write_data = 32'h12345678;

        #10;
        write_enable = 0;
        $display("Security Alert = %b", security_alert);

        // Memory test
        #10;
        write_enable = 1;
        address = 8'h10;
        write_data = 32'h12345678;

        #10;
        write_enable = 0;
        #1;
        $display("Memory Read Data = %h", read_data);

        #20;
        $display("OpenTitan SoC Simulation Completed");

        $finish;

    end

endmodule
