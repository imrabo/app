


import data from "./data.json"
import { DataTable } from "@/components/custom/dashboard/data-table"

export default function TeamScreen() {
    return (
        <>
            <div className="p-5">
                <DataTable data={data} />
            </div>
        </>
    )
}
