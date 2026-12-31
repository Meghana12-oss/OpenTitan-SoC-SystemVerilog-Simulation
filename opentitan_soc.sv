module opentitan_soc (
    input logic clk,
    input logic reset,
    input logic write_enable,
    input logic [7:0] address,
    input logic [31:0] write_data,
    output logic [31:0] read_data,
    output logic [7:0] gpio_out,
    output logic security_alert
);

    logic [31:0] memory [0:15];
    integer i;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            gpio_out <= 0;
            security_alert <= 0;

            for (i = 0; i < 16; i = i + 1)
                memory[i] <= 0;
        end
        else if (write_enable) begin
            case (address)
                8'h00:
                    gpio_out <= write_data[7:0];

                8'h04: begin
                    if (write_data == 32'hDEADBEEF)
                        security_alert <= 0;
                    else
                        security_alert <= 1;
                end

                default: begin
                    if (address >= 8'h10 && address <= 8'h4C)
                        memory[(address - 8'h10) >> 2] <= write_data;
                end
            endcase
        end
    end

    always_comb begin
        read_data = 0;

        case (address)
            8'h00: read_data = {24'b0, gpio_out};
            8'h04: read_data = {31'b0, security_alert};

            default: begin
                if (address >= 8'h10 && address <= 8'h4C)
                    read_data = memory[(address - 8'h10) >> 2];
            end
        endcase
    end

endmodule